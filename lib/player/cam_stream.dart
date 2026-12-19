import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path_provider/path_provider.dart';
import '../data/camera.dart';

enum StreamStatus { connecting, live, reconnecting }

/// Um CamStream = um Player (libmpv/FFmpeg, decode por hardware) + lógica de
/// reconexão. Um único tipo serve para card, mosaico e player em tela cheia.
class CamStream {
  CamStream(this.cam, {bool sub = true}) : _sub = sub {
    _init();
  }

  final Camera cam;
  bool _sub;
  bool get isSub => _sub;

  final Player player = Player(
    configuration: const PlayerConfiguration(bufferSize: 2 * 1024 * 1024, logLevel: MPVLogLevel.error),
  );
  late final VideoController video = VideoController(player);

  final status = ValueNotifier(StreamStatus.connecting);
  final kbps = ValueNotifier<int>(0);
  final recording = ValueNotifier<bool>(false);

  Timer? _watchdog, _speed, _retryTimer;
  int _retry = 0;
  bool _disposed = false;
  DateTime _lastProgress = DateTime.now();
  String? _recPath;

  Future<void> _init() async {
    final np = player.platform as NativePlayer;
    // Baixa latência + RTSP sobre TCP (mais estável em Wi-Fi/4G).
    await np.setProperty('profile', 'low-latency');
    await np.setProperty('cache', 'no');
    await np.setProperty('demuxer-lavf-o', 'rtsp_transport=tcp');
    await np.setProperty('network-timeout', '8');
    await np.setProperty('audio', 'no'); // áudio liga sob demanda (ver setMuted)

    player.stream.position.listen((_) {
      _lastProgress = DateTime.now();
      _retry = 0;
      if (status.value != StreamStatus.live) status.value = StreamStatus.live;
    });
    player.stream.error.listen((_) => _scheduleReconnect());
    player.stream.completed.listen((done) { if (done) _scheduleReconnect(); });

    // Watchdog: sem avanço de frames por 8 s => reconecta.
    _watchdog = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_disposed) return;
      if (DateTime.now().difference(_lastProgress).inSeconds > 8) _scheduleReconnect();
    });
    // Taxa de dados (KB/s) a partir do bitrate de vídeo reportado pelo mpv.
    _speed = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (_disposed) return;
      final v = double.tryParse(await np.getProperty('video-bitrate')) ?? 0;
      kbps.value = (v / 8 / 1024).round();
    });
    await _open();
  }

  Future<void> _open() async {
    if (_disposed) return;
    status.value = _retry == 0 ? StreamStatus.connecting : StreamStatus.reconnecting;
    _lastProgress = DateTime.now();
    try {
      await player.open(Media(cam.urlFor(sub: _sub)), play: true);
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed || (_retryTimer?.isActive ?? false)) return;
    status.value = StreamStatus.reconnecting;
    final delay = Duration(seconds: min(15, 1 << min(_retry, 4))); // 1,2,4,8,15...
    _retry++;
    _retryTimer = Timer(delay, _open);
  }

  Future<void> setQuality({required bool sub}) async {
    if (_sub == sub) return;
    _sub = sub;
    _retry = 0;
    await _open();
  }

  Future<void> setMuted(bool muted) async =>
      (player.platform as NativePlayer).setProperty('audio', muted ? 'no' : 'auto');

  Future<void> pause() => player.pause();
  Future<void> resume() async { _retry = 0; await _open(); }

  Future<void> takePhoto() async {
    final bytes = await player.screenshot(format: 'image/jpeg');
    if (bytes == null) return;
    if (!await Gal.hasAccess()) await Gal.requestAccess();
    await Gal.putImageBytes(bytes, name: 'vigia_${DateTime.now().millisecondsSinceEpoch}');
  }

  /// Grava sem re-encodar (stream-record do mpv: cópia direta do stream).
  Future<void> toggleRecord() async {
    final np = player.platform as NativePlayer;
    if (!recording.value) {
      final dir = await getTemporaryDirectory();
      _recPath = '${dir.path}/vigia_${DateTime.now().millisecondsSinceEpoch}.mkv';
      await np.setProperty('stream-record', _recPath!);
      recording.value = true;
    } else {
      await np.setProperty('stream-record', '');
      recording.value = false;
      final p = _recPath;
      if (p != null && File(p).existsSync()) {
        if (!await Gal.hasAccess()) await Gal.requestAccess();
        await Gal.putVideo(p);
      }
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _watchdog?.cancel(); _speed?.cancel(); _retryTimer?.cancel();
    if (recording.value) await toggleRecord();
    await player.dispose();
  }
}

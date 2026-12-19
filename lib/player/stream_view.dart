import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../core/theme.dart';
import 'cam_stream.dart';

/// Vídeo + overlay de status (conectando / reconectando) e KB/s.
class StreamView extends StatelessWidget {
  const StreamView({super.key, required this.stream, this.showRate = true, this.fit = BoxFit.cover});
  final CamStream stream;
  final bool showRate;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        const ColoredBox(color: Colors.black),
        Video(controller: stream.video, controls: NoVideoControls, fit: fit),
        ValueListenableBuilder(
          valueListenable: stream.status,
          builder: (_, s, __) => s == StreamStatus.live
              ? const SizedBox.shrink()
              : Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.5, color: kOnline)),
                    const SizedBox(height: 8),
                    Text(s == StreamStatus.connecting ? 'Conectando…' : 'Reconectando…',
                        style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ]),
                ),
        ),
        if (showRate)
          Positioned(
            top: 8, right: 8,
            child: ValueListenableBuilder(
              valueListenable: stream.kbps,
              builder: (_, v, __) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
                child: Text('$v KB/s', style: const TextStyle(color: Colors.white, fontSize: 11)),
              ),
            ),
          ),
      ]);
}

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.stream});
  final CamStream stream;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: stream.status,
        builder: (_, s, __) => Container(
          width: 10, height: 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: s == StreamStatus.live ? kOnline : kOffline),
        ),
      );
}

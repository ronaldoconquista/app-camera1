import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/camera.dart';
import '../../data/events_repo.dart';
import '../../player/cam_stream.dart';
import '../../player/stream_view.dart';

class LivePage extends StatefulWidget {
  const LivePage({super.key, required this.cam});
  final Camera cam;
  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  late final CamStream s = CamStream(widget.cam, sub: appState.liveDefaultSub);
  bool _full = false, _muted = true, _sub = appState.liveDefaultSub;
  String _filter = 'Todos';

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    s.dispose();
    super.dispose();
  }

  void _toggleFull() {
    _full = !_full;
    SystemChrome.setPreferredOrientations(_full
        ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
        : DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(_full ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
    setState(() {});
  }

  // Zoom por pinça (InteractiveViewer). PIP nativo: ver README (roadmap).
  Widget get _video => InteractiveViewer(maxScale: 5, child: StreamView(stream: s, fit: BoxFit.contain));

  @override
  Widget build(BuildContext context) {
    if (_full) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(children: [
          Positioned.fill(child: _video),
          Positioned(top: 12, left: 12, child: IconButton.filledTonal(icon: const Icon(Icons.fullscreen_exit), onPressed: _toggleFull)),
        ]),
      );
    }
    final events = EventsRepo.recent(camera: widget.cam.name)
        .where((e) => _filter == 'Todos' || e.type == _filter)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cam.name),
        actions: [IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {})],
      ),
      body: ListView(children: [
        AspectRatio(aspectRatio: 16 / 9, child: _video),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(
              icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
              onPressed: () { _muted = !_muted; s.setMuted(_muted); setState(() {}); },
            ),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [ButtonSegment(value: true, label: Text('SD')), ButtonSegment(value: false, label: Text('HD'))],
              selected: {_sub},
              onSelectionChanged: (v) { _sub = v.first; s.setQuality(sub: _sub); setState(() {}); },
            ),
            IconButton(icon: const Icon(Icons.photo_camera_outlined), onPressed: s.takePhoto),
            ValueListenableBuilder(
              valueListenable: s.recording,
              builder: (_, r, __) => IconButton(
                icon: Icon(r ? Icons.stop_circle : Icons.fiber_manual_record, color: r ? Colors.redAccent : null),
                onPressed: s.toggleRecord,
              ),
            ),
            IconButton(icon: const Icon(Icons.fullscreen), onPressed: _toggleFull),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            const Text('Eventos', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            const Spacer(),
            for (final f in ['Todos', 'Humano', 'Movimento'])
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ChoiceChip(label: Text(f), selected: _filter == f, onSelected: (_) => setState(() => _filter = f)),
              ),
          ]),
        ),
        for (final e in events)
          ListTile(
            leading: const CircleAvatar(backgroundColor: kOnline, child: Icon(Icons.directions_run, color: Colors.white)),
            title: Text('${e.type} detectado'),
            subtitle: Text('${e.time.hour.toString().padLeft(2, '0')}:${e.time.minute.toString().padLeft(2, '0')}'),
            onTap: () {}, // TODO: abrir trecho gravado (SD/NVR) a partir de e.time
          ),
      ]),
    );
  }
}

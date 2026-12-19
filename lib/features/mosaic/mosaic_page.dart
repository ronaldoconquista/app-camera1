import 'package:flutter/material.dart';
import '../../data/app_state.dart';
import '../../player/cam_stream.dart';
import '../../player/stream_view.dart';
import '../live/live_page.dart';

/// Mosaico usa SEMPRE o substream. Máximo de 4 players simultâneos (2x2)
/// ou lista vertical 1xN (também limitada a 4 por vez).
class MosaicPage extends StatefulWidget {
  const MosaicPage({super.key});
  @override
  State<MosaicPage> createState() => _MosaicPageState();
}

class _MosaicPageState extends State<MosaicPage> {
  bool _grid = true;
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final all = appState.cameras;
    final pages = (all.length / 4).ceil().clamp(1, 99);
    final cams = all.skip(_page * 4).take(4).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          const Text('Mosaico', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const Spacer(),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, icon: Icon(Icons.grid_view_rounded), label: Text('2x2')),
              ButtonSegment(value: false, icon: Icon(Icons.view_agenda_outlined), label: Text('1xN')),
            ],
            selected: {_grid},
            onSelectionChanged: (v) => setState(() => _grid = v.first),
          ),
        ]),
      ),
      Expanded(
        child: cams.isEmpty
            ? const Center(child: Text('Adicione câmeras na aba Início.'))
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.count(
                  key: ValueKey('$_grid-$_page'),
                  crossAxisCount: _grid ? 2 : 1,
                  mainAxisSpacing: 10, crossAxisSpacing: 10,
                  childAspectRatio: 16 / 9,
                  children: [for (final c in cams) _Tile(key: ValueKey(c.id), cam: c)],
                ),
              ),
      ),
      if (pages > 1)
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(icon: const Icon(Icons.chevron_left), onPressed: _page > 0 ? () => setState(() => _page--) : null),
            Text('${_page + 1}/$pages'),
            IconButton(icon: const Icon(Icons.chevron_right), onPressed: _page < pages - 1 ? () => setState(() => _page++) : null),
          ]),
        ),
    ]);
  }
}

class _Tile extends StatefulWidget {
  const _Tile({super.key, required this.cam});
  final dynamic cam;
  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  late final CamStream s = CamStream(widget.cam, sub: true);
  @override
  void dispose() { s.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LivePage(cam: widget.cam))),
          child: Stack(fit: StackFit.expand, children: [
            StreamView(stream: s),
            Positioned(left: 8, bottom: 8, child: Row(children: [
              StatusDot(stream: s), const SizedBox(width: 6),
              Text(widget.cam.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, shadows: [Shadow(blurRadius: 4)])),
            ])),
          ]),
        ),
      );
}

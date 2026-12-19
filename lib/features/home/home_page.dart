import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/camera.dart';
import '../../player/cam_stream.dart';
import '../../player/stream_view.dart';
import '../add_camera/add_device_page.dart';
import '../live/live_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final cams = appState.camerasHere;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
            Row(children: [
              Expanded(
                child: PopupMenuButton<String>(
                  onSelected: appState.setLocation,
                  itemBuilder: (_) => [for (final l in appState.locations) PopupMenuItem(value: l, child: Text(l))],
                  child: Row(children: [
                    Flexible(child: Text(appState.location, overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700))),
                    const Icon(Icons.expand_more),
                  ]),
                ),
              ),
              IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
              IconButton.filled(
                icon: const Icon(Icons.add),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddDevicePage())),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _QuickCard(icon: Icons.grid_view_rounded, label: 'Mosaico', color: kTeal)),
              const SizedBox(width: 12),
              Expanded(child: _QuickCard(icon: Icons.notifications_active_rounded, label: 'Eventos recentes', color: kOnline)),
            ]),
            const SizedBox(height: 16),
            if (cams.isEmpty)
              const AppCard(child: Text('Nenhuma câmera ainda. Toque em "+" e escaneie o QR code da etiqueta da câmera.')),
            for (final c in cams) Padding(padding: const EdgeInsets.only(bottom: 14), child: CameraCard(cam: c)),
          ]);
        },
      );
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.icon, required this.label, required this.color});
  final IconData icon; final String label; final Color color;
  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Row(children: [
          CircleAvatar(backgroundColor: color.withOpacity(.15), child: Icon(icon, color: color)),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}

/// Card com preview ao vivo no SUBSTREAM (leve). Só existe enquanto visível:
/// ListView lazy + dispose() ao sair da tela.
class CameraCard extends StatefulWidget {
  const CameraCard({super.key, required this.cam});
  final Camera cam;
  @override
  State<CameraCard> createState() => _CameraCardState();
}

class _CameraCardState extends State<CameraCard> {
  late final CamStream s = CamStream(widget.cam, sub: true);

  @override
  void dispose() { s.dispose(); super.dispose(); }

  Future<void> _openLive() async {
    await s.pause(); // libera banda/CPU enquanto o player grande está aberto
    if (!mounted) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => LivePage(cam: widget.cam)));
    if (mounted) s.resume();
  }

  @override
  Widget build(BuildContext context) => AppCard(
        padding: EdgeInsets.zero,
        child: Column(children: [
          GestureDetector(
            onTap: _openLive,
            child: AspectRatio(aspectRatio: 16 / 9, child: StreamView(stream: s)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
            child: Row(children: [
              StatusDot(stream: s),
              const SizedBox(width: 8),
              Expanded(child: Text(widget.cam.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
              PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'del') { appState.removeCamera(widget.cam); return; }
                  final c = TextEditingController(text: widget.cam.name);
                  final n = await showDialog<String>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Renomear'),
                      content: TextField(controller: c, autofocus: true),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                        FilledButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Salvar')),
                      ],
                    ),
                  );
                  if (n != null && n.isNotEmpty) appState.renameCamera(widget.cam, n);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'ren', child: Text('Renomear')),
                  PopupMenuItem(value: 'del', child: Text('Remover')),
                ],
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              IconButton(icon: const Icon(Icons.photo_camera_outlined), onPressed: s.takePhoto),
              ValueListenableBuilder(
                valueListenable: s.recording,
                builder: (_, r, __) => IconButton(
                  icon: Icon(r ? Icons.stop_circle : Icons.videocam_outlined, color: r ? Colors.redAccent : null),
                  onPressed: s.toggleRecord,
                ),
              ),
              IconButton(icon: const Icon(Icons.shield_outlined), onPressed: () {}), // Detecção/IA
            ]),
          ),
        ]),
      );
}

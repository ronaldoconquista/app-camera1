import 'package:flutter/material.dart';
import '../../core/label_parser.dart';
import '../../core/lan.dart';
import '../../core/rtsp_probe.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/cam_model.dart';
import '../../data/camera.dart';
import 'qr_scan_page.dart';

/// "Introduza o número de série e o código de segurança" (como no Imou).
/// Depois do Próximo o app procura a câmera na rede Wi-Fi e valida o código.
class DeviceSetupPage extends StatefulWidget {
  const DeviceSetupPage({super.key, required this.model, this.sn = '', this.code = '', this.pickModel = false});
  final CamModel model;
  final String sn, code;
  final bool pickModel;
  @override
  State<DeviceSetupPage> createState() => _DeviceSetupPageState();
}

class _DeviceSetupPageState extends State<DeviceSetupPage> {
  late CamModel model = widget.model;
  late final name = TextEditingController(text: widget.pickModel ? 'Câmera' : widget.model.label);
  late final sn = TextEditingController(text: widget.sn);
  late final code = TextEditingController(text: widget.code);
  bool busy = false;
  String status = '';
  List<String> hosts = [];

  Future<void> _qr() async {
    final r = await Navigator.push<LabelInfo>(context, MaterialPageRoute(builder: (_) => const QrScanPage()));
    if (r == null) return;
    setState(() {
      if (r.sn != null) sn.text = r.sn!;
      if (r.code != null) code.text = r.code!;
    });
  }

  Future<void> _next() async {
    final c = code.text.trim();
    if (sn.text.trim().isEmpty) {
      setState(() => status = 'Informe o número de série (ou escaneie o QR code).');
      return;
    }
    setState(() { busy = true; hosts = []; status = 'Procurando câmeras na sua rede Wi-Fi…'; });
    final found = await scanRtspHosts();
    if (!mounted) return;
    if (found.isEmpty) {
      setState(() {
        busy = false;
        status = 'Nenhuma câmera encontrada nesta rede. Confira se o celular está no mesmo Wi-Fi da câmera. '
            'Modelos 4G (como o Cruiser 4G) só funcionam aqui se também estiverem no Wi-Fi.';
      });
      return;
    }
    if (c.isEmpty) {
      setState(() { busy = false; hosts = found; status = 'Encontrei ${found.length} dispositivo(s). Digite o código de segurança e toque em Próximo para validar.'; });
      return;
    }
    setState(() => status = 'Validando o código de segurança…');
    final res = await Future.wait(found.map((ip) => probeRtsp(ip, 'admin', c).then((p) => MapEntry(ip, p))));
    if (!mounted) return;
    final ok = res.where((e) => e.value == Probe.ok).map((e) => e.key).toList();
    if (ok.length == 1) return _save(ok.first);
    if (ok.length > 1) {
      setState(() { busy = false; hosts = ok; status = 'Mais de uma câmera aceitou esse código. Escolha a certa:'; });
      return;
    }
    final wrong = res.where((e) => e.value == Probe.wrongPassword).map((e) => e.key).toList();
    setState(() {
      busy = false;
      hosts = found;
      status = wrong.isNotEmpty
          ? 'Achei a câmera, mas o código de segurança não confere. Confira a etiqueta (usuário: admin).'
          : 'Achei dispositivos com RTSP, mas nenhum respondeu como câmera. O RTSP pode estar desativado no modelo.';
    });
  }

  Future<void> _save(String ip) async {
    final c = code.text.trim();
    await appState.addCamera(Camera(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.text.trim().isEmpty ? model.label : name.text.trim(),
      mainUrl: 'rtsp://$ip:554/cam/realmonitor?channel=1&subtype=0',
      subUrl: 'rtsp://$ip:554/cam/realmonitor?channel=1&subtype=1',
      user: 'admin', pass: c, location: appState.location,
      model: model.label, serial: sn.text.trim(),
    ));
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(model.label)),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          if (widget.pickModel) ...[
            const Text('Modelo'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final m in CamModel.values)
                ChoiceChip(label: Text(m.label), selected: model == m, onSelected: (_) => setState(() => model = m)),
            ]),
            const SizedBox(height: 16),
          ],
          const Text('Introduza o número de série e o código de segurança da etiqueta do dispositivo.',
              style: TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          OutlinedButton.icon(onPressed: busy ? null : _qr, icon: const Icon(Icons.qr_code_scanner), label: const Text('Escanear QR code')),
          const SizedBox(height: 12),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome da câmera', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: sn, textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Número de série (S/N)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: code, textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Código de segurança', border: OutlineInputBorder())),
          const SizedBox(height: 6),
          const Text('Esse código é a senha da câmera (usuário: admin).', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 16),
          if (status.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: kOnline.withOpacity(.12), borderRadius: BorderRadius.circular(14)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (busy) const Padding(padding: EdgeInsets.only(right: 10, top: 2), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))),
                Expanded(child: Text(status)),
              ]),
            ),
          for (final ip in hosts)
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: Text(ip),
              subtitle: const Text('Tocar para usar este dispositivo'),
              onTap: code.text.trim().isEmpty ? null : () => _save(ip),
            ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: kTeal),
            onPressed: busy ? null : _next,
            child: const Text('Próximo'),
          ),
        ]),
      );
}

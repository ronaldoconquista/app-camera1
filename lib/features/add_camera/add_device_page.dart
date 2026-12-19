import 'package:flutter/material.dart';
import '../../core/label_parser.dart';
import '../../core/theme.dart';
import '../../data/cam_model.dart';
import 'add_camera_page.dart';
import 'device_setup_page.dart';
import 'qr_scan_page.dart';

/// Tela "Adicionar dispositivo": QR code em destaque + categorias de câmera.
class AddDevicePage extends StatelessWidget {
  const AddDevicePage({super.key});

  Future<void> _scan(BuildContext context) async {
    final r = await Navigator.push<LabelInfo>(context, MaterialPageRoute(builder: (_) => const QrScanPage()));
    if (r == null || !context.mounted) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => DeviceSetupPage(model: CamModel.outdoorPT, sn: r.sn ?? '', code: r.code ?? '', pickModel: true),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Adicionar dispositivo')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          AppCard(
            onTap: () => _scan(context),
            child: Row(children: [
              const CircleAvatar(radius: 26, backgroundColor: kOnline, child: Icon(Icons.qr_code_scanner, color: Colors.white, size: 28)),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Escanear QR code', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                  SizedBox(height: 2),
                  Text('Leia a etiqueta da câmera (funciona para todos os modelos)'),
                ]),
              ),
              const Icon(Icons.chevron_right),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Ou escolha o modelo', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 10),
          for (final m in CamModel.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DeviceSetupPage(model: m))),
                child: Row(children: [
                  CircleAvatar(backgroundColor: kTeal.withOpacity(.12), child: Icon(m.icon, color: kTeal)),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    Text(m.hint, style: const TextStyle(fontSize: 12)),
                  ])),
                  const Icon(Icons.chevron_right),
                ]),
              ),
            ),
          AppCard(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCameraPage())),
            child: const Row(children: [
              CircleAvatar(child: Icon(Icons.link)),
              SizedBox(width: 14),
              Expanded(child: Text('Outros (URL RTSP/HLS manual)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
              Icon(Icons.chevron_right),
            ]),
          ),
        ]),
      );
}

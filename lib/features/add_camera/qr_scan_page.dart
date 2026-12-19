import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/label_parser.dart';
import '../../core/theme.dart';

class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});
  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  bool _done = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, title: const Text('Escanear QR code')),
        body: Stack(children: [
          MobileScanner(
            onDetect: (cap) {
              if (_done) return;
              final v = cap.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
              if (v == null || v.isEmpty) return;
              _done = true;
              Navigator.pop(context, parseLabel(v));
            },
            errorBuilder: (_, e, __) => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Não foi possível abrir a câmera do celular. Permita o acesso à câmera nas permissões do app.',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 240, height: 240,
              decoration: BoxDecoration(border: Border.all(color: kOnline, width: 3), borderRadius: BorderRadius.circular(24)),
            ),
          ),
          const Positioned(
            left: 24, right: 24, bottom: 48,
            child: Text('Aponte para o QR code da etiqueta, no corpo da câmera ou na caixa.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 15)),
          ),
        ]),
      );
}

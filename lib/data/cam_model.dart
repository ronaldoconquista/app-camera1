import 'package:flutter/material.dart';

/// Categorias de câmera, iguais às do app Imou ("Adicionar dispositivo").
/// Todas usam o mesmo padrão RTSP (Dahua/Imou); muda só nome e ícone.
enum CamModel {
  cube('Cube Camera', 'Interna, compacta', Icons.camera_indoor),
  outdoorPT('Outdoor P&T', 'Externa com giro (Cruiser, Ranger)', Icons.camera_outdoor),
  bullet('Bullet', 'Externa fixa', Icons.videocam),
  turretDome('Turret & Dome', 'Teto / parede', Icons.album_outlined);

  const CamModel(this.label, this.hint, this.icon);
  final String label, hint;
  final IconData icon;
}

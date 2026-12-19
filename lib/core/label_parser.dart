/// Dados lidos do QR code da etiqueta.
class LabelInfo {
  LabelInfo({this.sn, this.code, required this.raw});
  final String? sn, code;
  final String raw;
}

/// O QR da etiqueta Imou normalmente traz só o número de série; alguns
/// modelos trazem também o código de segurança. Lemos os dois formatos e
/// deixamos tudo editável na tela seguinte.
LabelInfo parseLabel(String raw) {
  final up = raw.toUpperCase();
  String? sn, code;

  sn = RegExp(r'(?:S/?N|SERIAL)[^A-Z0-9]*([A-Z0-9]{8,20})').firstMatch(up)?.group(1);
  code = RegExp(r'(?:SAFETY\s*CODE|DEVICE\s*CODE|PASSWORD|PWD)[^A-Z0-9]*([A-Z0-9]{6,10})').firstMatch(up)?.group(1);

  final tokens = up.split(RegExp(r'[^A-Z0-9]+')).where((t) => t.isNotEmpty).toList();
  sn ??= tokens.where((t) => t.length >= 10 && t.length <= 20 && RegExp(r'\d').hasMatch(t)).firstOrNull;
  code ??= tokens.where((t) => t != sn && RegExp(r'^L[0-9A-Z]{7}$').hasMatch(t)).firstOrNull;

  return LabelInfo(sn: sn, code: code, raw: raw);
}

import 'dart:io';

/// Varre a sub-rede /24 do celular procurando a porta RTSP (554) aberta.
Future<List<String>> scanRtspHosts({int port = 554}) async {
  final ifs = await NetworkInterface.list(type: InternetAddressType.IPv4);
  String? base;
  for (final i in ifs) {
    for (final a in i.addresses) {
      if (!a.isLoopback) base ??= a.address.substring(0, a.address.lastIndexOf('.'));
    }
  }
  if (base == null) return [];
  final hits = <String>[];
  await Future.wait([
    for (var n = 1; n < 255; n++)
      () async {
        try {
          final s = await Socket.connect('$base.$n', port, timeout: const Duration(milliseconds: 600));
          s.destroy();
          hits.add('$base.$n');
        } catch (_) {}
      }()
  ]);
  hits.sort((a, b) => int.parse(a.split('.').last).compareTo(int.parse(b.split('.').last)));
  return hits;
}

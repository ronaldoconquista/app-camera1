import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

enum Probe { ok, wrongPassword, unreachable }

String _md5(String s) => md5.convert(utf8.encode(s)).toString();

Future<String?> _send(String ip, int port, String req) async {
  Socket? s;
  try {
    s = await Socket.connect(ip, port, timeout: const Duration(seconds: 2));
    s.write(req);
    final buf = StringBuffer();
    final done = Completer<void>();
    void fin() { if (!done.isCompleted) done.complete(); }
    final sub = s.listen(
      (d) { buf.write(latin1.decode(d, allowInvalid: true)); if (buf.toString().contains('\r\n\r\n')) fin(); },
      onDone: fin,
      onError: (_) => fin(),
    );
    await done.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    await sub.cancel();
    return buf.isEmpty ? null : buf.toString();
  } catch (_) {
    return null;
  } finally {
    s?.destroy();
  }
}

String _req(String url, [String? auth]) =>
    'DESCRIBE $url RTSP/1.0\r\nCSeq: 1\r\nAccept: application/sdp\r\nUser-Agent: Vigia\r\n'
    '${auth != null ? 'Authorization: $auth\r\n' : ''}\r\n';

int _status(String r) => int.tryParse(RegExp(r'^RTSP/\d\.\d (\d+)').firstMatch(r)?.group(1) ?? '') ?? 0;

/// Confirma se [ip] é uma câmera que aceita usuário/senha (Digest ou Basic).
/// Nas câmeras Imou, o usuário é "admin" e a senha é o código de segurança.
Future<Probe> probeRtsp(String ip, String user, String pass,
    {int port = 554, String path = '/cam/realmonitor?channel=1&subtype=1'}) async {
  final url = 'rtsp://$ip:$port$path';
  final r1 = await _send(ip, port, _req(url));
  if (r1 == null) return Probe.unreachable;
  final st = _status(r1);
  if (st == 200) return Probe.ok;
  if (st != 401) return Probe.unreachable;

  String auth;
  final d = RegExp(r'WWW-Authenticate:\s*Digest\s+([^\r\n]+)', caseSensitive: false).firstMatch(r1);
  if (d != null) {
    String? f(String k) => RegExp('$k="([^"]*)"').firstMatch(d.group(1)!)?.group(1);
    final realm = f('realm') ?? '', nonce = f('nonce') ?? '';
    final ha1 = _md5('$user:$realm:$pass');
    final ha2 = _md5('DESCRIBE:$url');
    final resp = _md5('$ha1:$nonce:$ha2');
    auth = 'Digest username="$user", realm="$realm", nonce="$nonce", uri="$url", response="$resp"';
  } else {
    auth = 'Basic ${base64.encode(utf8.encode('$user:$pass'))}';
  }
  final r2 = await _send(ip, port, _req(url, auth));
  if (r2 == null) return Probe.unreachable;
  return _status(r2) == 200 ? Probe.ok : Probe.wrongPassword;
}

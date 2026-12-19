class Camera {
  Camera({
    required this.id,
    required this.name,
    required this.mainUrl,
    this.subUrl = '',
    this.user = '',
    this.pass = '',
    this.location = 'Minha casa',
    this.model = '',
    this.serial = '',
  });

  String id, name, mainUrl, subUrl, user, pass, location, model, serial;

  /// Monta a URL final com credenciais (só em memória; o disco usa SecureStorage).
  String urlFor({required bool sub}) {
    final raw = (sub && subUrl.isNotEmpty) ? subUrl : mainUrl;
    if (user.isEmpty) return raw;
    final u = Uri.parse(raw);
    if (u.userInfo.isNotEmpty) return raw;
    return u
        .replace(userInfo: '${Uri.encodeComponent(user)}:${Uri.encodeComponent(pass)}')
        .toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'mainUrl': mainUrl, 'subUrl': subUrl,
        'user': user, 'pass': pass, 'location': location,
        'model': model, 'serial': serial,
      };

  factory Camera.fromJson(Map<String, dynamic> j) => Camera(
        id: j['id'], name: j['name'], mainUrl: j['mainUrl'],
        subUrl: j['subUrl'] ?? '', user: j['user'] ?? '',
        pass: j['pass'] ?? '', location: j['location'] ?? 'Minha casa',
        model: j['model'] ?? '', serial: j['serial'] ?? '',
      );
}

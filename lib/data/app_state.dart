import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'camera.dart';

final appState = AppState();

/// Estado global mínimo (sem pacotes extras). Tudo é persistido no
/// Keystore (Android) / Keychain (iOS) via flutter_secure_storage.
class AppState extends ChangeNotifier {
  final _s = const FlutterSecureStorage();

  List<Camera> cameras = [];
  List<String> locations = ['Minha casa'];
  String location = 'Minha casa';
  ThemeMode themeMode = ThemeMode.system;
  bool liveDefaultSub = false; // abrir o ao vivo em SD (dados móveis)

  List<Camera> get camerasHere => cameras.where((c) => c.location == location).toList();

  Future<void> load() async {
    final raw = await _s.read(key: 'cameras');
    if (raw != null) {
      cameras = (jsonDecode(raw) as List).map((e) => Camera.fromJson(e)).toList();
      locations = {'Minha casa', ...cameras.map((c) => c.location)}.toList();
    }
    themeMode = ThemeMode.values.byName(await _s.read(key: 'theme') ?? 'system');
    liveDefaultSub = (await _s.read(key: 'liveSub')) == '1';
  }

  Future<void> _saveCams() => _s.write(key: 'cameras', value: jsonEncode(cameras.map((c) => c.toJson()).toList()));

  Future<void> addCamera(Camera c) async {
    cameras.add(c);
    if (!locations.contains(c.location)) locations.add(c.location);
    await _saveCams();
    notifyListeners();
  }

  Future<void> removeCamera(Camera c) async {
    cameras.removeWhere((x) => x.id == c.id);
    await _saveCams();
    notifyListeners();
  }

  Future<void> renameCamera(Camera c, String name) async {
    c.name = name;
    await _saveCams();
    notifyListeners();
  }

  void setLocation(String l) { location = l; notifyListeners(); }

  Future<void> setTheme(ThemeMode m) async {
    themeMode = m;
    await _s.write(key: 'theme', value: m.name);
    notifyListeners();
  }

  Future<void> setLiveSub(bool v) async {
    liveDefaultSub = v;
    await _s.write(key: 'liveSub', value: v ? '1' : '0');
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'core/theme.dart';
import 'data/app_state.dart';
import 'shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await appState.load();
  runApp(const VigiaApp());
}

class VigiaApp extends StatelessWidget {
  const VigiaApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: appState,
        builder: (_, __) => MaterialApp(
          title: 'Vigia',
          debugShowCheckedModeBanner: false,
          themeMode: appState.themeMode,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          home: const Shell(),
        ),
      );
}

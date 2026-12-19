import 'package:flutter/material.dart';

const kTeal = Color(0xFF0E7C86); // azul petróleo (primária)
const kCyan = Color(0xFF4FD1DC); // ciano (primária no escuro)
const kOnline = Color(0xFF1FCB8F); // verde esmeralda/menta (status)
const kOffline = Color(0xFF8A9AA0);

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: kTeal,
    brightness: b,
    primary: dark ? kCyan : kTeal,
    secondary: kOnline,
    surface: dark ? const Color(0xFF121E23) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF0B1418) : const Color(0xFFF1F7F8),
    fontFamily: 'Roboto',
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: kOnline.withOpacity(.22),
      height: 64,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      selectedColor: kOnline.withOpacity(.25),
    ),
  );
}

/// Cartão arredondado padrão do app.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Material(
      color: s.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

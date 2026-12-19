import 'package:flutter/material.dart';
import 'features/home/home_page.dart';
import 'features/mosaic/mosaic_page.dart';
import 'features/events/events_page.dart';
import 'features/settings/settings_page.dart';

/// Só a aba ativa é construída (sem IndexedStack): ao trocar de aba,
/// os players da aba anterior são descartados e a RAM é liberada.
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  static const _pages = [HomePage(), MosaicPage(), EventsPage(), SettingsPage()];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: _pages[_i]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: (v) => setState(() => _i = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Início'),
            NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded), label: 'Mosaico'),
            NavigationDestination(icon: Icon(Icons.notifications_none), selectedIcon: Icon(Icons.notifications), label: 'Eventos'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Ajustes'),
          ],
        ),
      );
}

import 'package:material_ui/material_ui.dart';

import '../data/repositories/product_repository.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/products/products_screen.dart';
import '../features/reminders/reminders_screen.dart';
import '../features/scan/scan_screen.dart';
import '../features/settings/settings_screen.dart';

/// The app shell: app bar, bottom navigation and the central Scan action.
class AppScaffold extends StatefulWidget {
  const AppScaffold({super.key, required this.repository});

  final ProductRepository repository;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  int _index = 0;

  static const List<String> _titles = <String>[
    'Dashboard',
    'Products',
    'Reminders',
    'Settings',
  ];

  late final List<Widget> _screens = <Widget>[
    const DashboardScreen(),
    ProductsScreen(repository: widget.repository),
    const RemindersScreen(),
    const SettingsScreen(),
  ];

  Future<void> _openScan() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ScanScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(index: _index, children: _screens),
      floatingActionButton: FloatingActionButton(
        onPressed: _openScan,
        tooltip: 'Scan product',
        child: const Icon(Icons.qr_code_scanner),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Reminders',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

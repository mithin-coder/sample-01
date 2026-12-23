import 'package:material_ui/material_ui.dart';

import '../core/services/expiry_notifier.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/settings_store.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/products/products_screen.dart';
import '../features/reminders/reminders_screen.dart';
import '../features/scan/scan_screen.dart';
import '../features/settings/settings_screen.dart';

/// The app shell: app bar, bottom navigation and the central Scan action.
class AppScaffold extends StatefulWidget {
  const AppScaffold({
    super.key,
    required this.repository,
    required this.settings,
    required this.notifier,
  });

  final ProductRepository repository;
  final SettingsStore settings;
  final ExpiryNotifier notifier;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  int _index = 0;

  /// Bumped after data changes so a tab reloads from the repository.
  int _dashboardVersion = 0;
  int _productsVersion = 0;
  int _remindersVersion = 0;

  static const List<String> _titles = <String>[
    'Dashboard',
    'Products',
    'Reminders',
    'Settings',
  ];

  List<Widget> _buildScreens() {
    return <Widget>[
      DashboardScreen(
        key: ValueKey<String>('dashboard-$_dashboardVersion'),
        repository: widget.repository,
        settings: widget.settings,
      ),
      ProductsScreen(
        key: ValueKey<String>('products-$_productsVersion'),
        repository: widget.repository,
      ),
      RemindersScreen(
        key: ValueKey<String>('reminders-$_remindersVersion'),
        repository: widget.repository,
        settings: widget.settings,
        notifier: widget.notifier,
      ),
      SettingsScreen(
        repository: widget.repository,
        settings: widget.settings,
      ),
    ];
  }

  Future<void> _openScan() async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ScanScreen(repository: widget.repository),
      ),
    );
    if (changed == true && mounted) {
      setState(() {
        _dashboardVersion++;
        _productsVersion++;
        _remindersVersion++;
        _index = 1; // Jump to Products so the new item is visible.
      });
    }
  }

  void _selectTab(int i) {
    setState(() {
      _index = i;
      // Reload the opened tab so it reflects the latest data.
      if (i == 0) _dashboardVersion++;
      if (i == 1) _productsVersion++;
      if (i == 2) _remindersVersion++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(index: _index, children: _buildScreens()),
      floatingActionButton: FloatingActionButton(
        onPressed: _openScan,
        tooltip: 'Scan product',
        child: const Icon(Icons.qr_code_scanner),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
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

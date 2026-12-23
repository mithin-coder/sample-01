import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/settings_store.dart';

/// App settings: theme, reminder lead time, notifications and data.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.repository,
    required this.settings,
  });

  final ProductRepository repository;
  final SettingsStore settings;

  static const List<int> _leadOptions = <int>[1, 3, 7, 14, 30];

  Future<void> _clearAll(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Clear all products?'),
        content: const Text(
          'Every tracked product will be deleted. This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await repository.deleteAll();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All products cleared')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (BuildContext context, Widget? child) {
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: <Widget>[
            const _SectionHeader('Appearance'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<ThemeMode>(
                segments: const <ButtonSegment<ThemeMode>>[
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: <ThemeMode>{settings.themeMode},
                onSelectionChanged: (Set<ThemeMode> selection) =>
                    settings.setThemeMode(selection.first),
              ),
            ),
            const Divider(),
            const _SectionHeader('Reminders'),
            ListTile(
              leading: const Icon(Icons.schedule_outlined),
              title: const Text('Default lead time'),
              trailing: DropdownButton<int>(
                value: settings.leadDays,
                onChanged: (int? value) {
                  if (value != null) settings.setLeadDays(value);
                },
                items: <DropdownMenuItem<int>>[
                  for (final int d in _leadOptions)
                    DropdownMenuItem<int>(value: d, child: Text('$d days')),
                ],
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Notifications'),
              subtitle: const Text('Daily digest when something needs attention'),
              value: settings.notificationsEnabled,
              onChanged: settings.setNotificationsEnabled,
            ),
            const Divider(),
            const _SectionHeader('Data'),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Clear all products…'),
              onTap: () => _clearAll(context),
            ),
            const Divider(),
            const _SectionHeader('About'),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text(AppConstants.appName),
              subtitle: Text('Version ${AppConstants.appVersion}'),
            ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

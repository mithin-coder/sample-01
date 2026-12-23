import 'package:material_ui/material_ui.dart';

import '../../widgets/empty_state.dart';

/// App settings: theme, reminder lead time, data (built in M6).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.settings_outlined,
      title: 'Settings',
      message: 'Theme, reminder lead time and data options will live here.',
    );
  }
}

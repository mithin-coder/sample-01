import 'package:material_ui/material_ui.dart';

import '../../widgets/empty_state.dart';

/// Daily check-in hub: expiry summary and the daily reminder.
/// Data arrives in M2+, the shell is ready from M1.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.dashboard_outlined,
      title: 'Your daily overview',
      message: 'Counts of fresh, expiring and expired products will appear here.',
    );
  }
}

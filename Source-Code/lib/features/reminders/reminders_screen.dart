import 'package:material_ui/material_ui.dart';

import '../../widgets/empty_state.dart';

/// Expiry reminders grouped by urgency (built in M5).
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.notifications_outlined,
      title: 'No reminders',
      message: 'Products close to expiry will be grouped here.',
    );
  }
}

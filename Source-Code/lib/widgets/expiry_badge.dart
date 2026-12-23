import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';

/// Small pill showing how urgent a product is (colour + icon + label).
class ExpiryBadge extends StatelessWidget {
  const ExpiryBadge({
    super.key,
    required this.status,
    required this.label,
  });

  final ExpiryStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (Color color, IconData icon) = switch (status) {
      ExpiryStatus.expired => (scheme.error, Icons.error_outline),
      ExpiryStatus.expiring => (const Color(0xFFF57C00), Icons.warning_amber_rounded),
      ExpiryStatus.fresh => (const Color(0xFF2E7D32), Icons.check_circle_outline),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

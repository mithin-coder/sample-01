import 'package:material_ui/material_ui.dart';

import '../../core/utils/category_icons.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/settings_store.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expiry_badge.dart';

/// Daily check-in hub: today's summary, status counts and what needs attention.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.repository,
    required this.settings,
  });

  final ProductRepository repository;
  final SettingsStore settings;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Product>? _products;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<Product> items = await widget.repository.getAll();
    if (!mounted) return;
    setState(() => _products = items);
  }

  @override
  Widget build(BuildContext context) {
    final List<Product>? products = _products;
    if (products == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final int lead = widget.settings.leadDays;
    final DateTime now = DateTime.now();
    final ColorScheme scheme = Theme.of(context).colorScheme;

    int expired = 0;
    int expiring = 0;
    int fresh = 0;
    final List<Product> attention = <Product>[];
    for (final Product p in products) {
      switch (ExpiryUtils.statusFor(p.expiryDate, leadDays: lead, today: now)) {
        case ExpiryStatus.expired:
          expired++;
          attention.add(p);
        case ExpiryStatus.expiring:
          expiring++;
          attention.add(p);
        case ExpiryStatus.fresh:
          fresh++;
      }
    }
    attention.sort((Product a, Product b) => a.expiryDate.compareTo(b.expiryDate));

    final int todayCount = expired + expiring;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: <Widget>[
        Text(
          'Today · ${ExpiryUtils.formatDate(now)}',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: todayCount == 0
                  ? const Color(0xFF2E7D32).withValues(alpha: 0.15)
                  : const Color(0xFFF57C00).withValues(alpha: 0.15),
              child: Icon(
                todayCount == 0
                    ? Icons.check_circle_outline
                    : Icons.notifications_active_outlined,
                color: todayCount == 0
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFFF57C00),
              ),
            ),
            title: Text(
              todayCount == 0
                  ? 'All good today'
                  : '$todayCount products need attention',
            ),
            subtitle: Text(
              todayCount == 0
                  ? 'Nothing is expiring in the next $lead days.'
                  : 'A daily reminder is sent when the app opens.',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: _SummaryCard(
                label: 'Fresh',
                count: fresh,
                color: const Color(0xFF2E7D32),
                icon: Icons.check_circle_outline,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryCard(
                label: 'Soon',
                count: expiring,
                color: const Color(0xFFF57C00),
                icon: Icons.warning_amber_rounded,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryCard(
                label: 'Expired',
                count: expired,
                color: scheme.error,
                icon: Icons.error_outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (products.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: EmptyState(
              icon: Icons.dashboard_outlined,
              title: 'Nothing to track yet',
              message: 'Add a product and its expiry date will show up here.',
            ),
          )
        else if (attention.isNotEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
            child: Text(
              'Needs attention',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final Product p in attention.take(5))
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(iconForCategory(p.category)),
                ),
                title: Text(p.name),
                subtitle: Text(ExpiryUtils.formatDate(p.expiryDate)),
                trailing: ExpiryBadge(
                  status: ExpiryUtils.statusFor(p.expiryDate, leadDays: lead),
                  label: ExpiryUtils.label(p.expiryDate, leadDays: lead),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  final String label;
  final int count;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: <Widget>[
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text('$count',
                style: text.headlineSmall?.copyWith(color: color)),
            Text(label, style: text.labelMedium),
          ],
        ),
      ),
    );
  }
}

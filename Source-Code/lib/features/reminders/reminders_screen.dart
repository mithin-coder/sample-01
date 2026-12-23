import 'package:material_ui/material_ui.dart';

import '../../core/services/expiry_notifier.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/settings_store.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expiry_badge.dart';

/// Expiry reminders grouped by urgency, with the daily-notification controls.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({
    super.key,
    required this.repository,
    required this.settings,
    required this.notifier,
  });

  final ProductRepository repository;
  final SettingsStore settings;
  final ExpiryNotifier notifier;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  static const List<int> _leadOptions = <int>[1, 3, 7, 14, 30];

  List<Product>? _products;
  int _leadDays = 7;
  bool _notify = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<Product> items = await widget.repository.getAll();
    if (!mounted) return;
    setState(() {
      _products = items;
      _leadDays = widget.settings.leadDays;
      _notify = widget.settings.notificationsEnabled;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    if (value) await widget.notifier.requestPermission();
    await widget.settings.setNotificationsEnabled(value);
    if (!mounted) return;
    setState(() => _notify = value);
  }

  Future<void> _changeLead(int? value) async {
    if (value == null) return;
    await widget.settings.setLeadDays(value);
    if (!mounted) return;
    setState(() => _leadDays = value);
  }

  Widget _section(String title, List<Product> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        for (final Product p in items)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(child: Icon(iconForCategory(p.category))),
              title: Text(p.name),
              subtitle: Text(ExpiryUtils.formatDate(p.expiryDate)),
              trailing: ExpiryBadge(
                status: ExpiryUtils.statusFor(p.expiryDate, leadDays: _leadDays),
                label: ExpiryUtils.label(p.expiryDate, leadDays: _leadDays),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> all = _products ?? <Product>[];
    if (_products == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final List<Product> expired = <Product>[];
    final List<Product> expiring = <Product>[];
    final List<Product> later = <Product>[];
    for (final Product p in all) {
      switch (ExpiryUtils.statusFor(p.expiryDate, leadDays: _leadDays)) {
        case ExpiryStatus.expired:
          expired.add(p);
        case ExpiryStatus.expiring:
          expiring.add(p);
        case ExpiryStatus.fresh:
          later.add(p);
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: <Widget>[
        SwitchListTile(
          value: _notify,
          onChanged: _toggleNotifications,
          title: const Text('Daily reminders'),
          subtitle: const Text('One digest per day when something needs attention'),
          secondary: const Icon(Icons.notifications_active_outlined),
        ),
        ListTile(
          leading: const Icon(Icons.schedule_outlined),
          title: const Text('Remind me before expiry'),
          trailing: DropdownButton<int>(
            value: _leadDays,
            onChanged: _changeLead,
            items: <DropdownMenuItem<int>>[
              for (final int d in _leadOptions)
                DropdownMenuItem<int>(value: d, child: Text('$d days')),
            ],
          ),
        ),
        const Divider(),
        if (all.isEmpty)
          const EmptyState(
            icon: Icons.notifications_outlined,
            title: 'No reminders',
            message: 'Products close to expiry will be grouped here.',
          )
        else ...<Widget>[
          _section('Expired', expired),
          _section('Expiring soon', expiring),
          _section('Later', later),
        ],
      ],
    );
  }
}

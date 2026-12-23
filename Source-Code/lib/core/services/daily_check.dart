import '../../data/repositories/product_repository.dart';
import '../../data/repositories/settings_store.dart';
import '../../data/models/product.dart';
import '../utils/date_utils.dart';
import 'expiry_notifier.dart';

/// Runs the once-per-day expiry check and sends a single digest notification.
class DailyCheck {
  DailyCheck({
    required this.repository,
    required this.settings,
    required this.notifier,
  });

  final ProductRepository repository;
  final SettingsStore settings;
  final ExpiryNotifier notifier;

  /// Returns true when a digest notification was sent.
  Future<bool> runIfNeeded({DateTime? now}) async {
    final DateTime moment = now ?? DateTime.now();
    final DateTime day = DateTime(moment.year, moment.month, moment.day);

    final DateTime? last = settings.lastCheckDate;
    final bool alreadyChecked = last != null &&
        last.year == day.year &&
        last.month == day.month &&
        last.day == day.day;
    if (alreadyChecked) return false;

    final List<Product> products = await repository.getAll();
    int expired = 0;
    int expiring = 0;
    for (final Product p in products) {
      final ExpiryStatus status = ExpiryUtils.statusFor(
        p.expiryDate,
        leadDays: settings.leadDays,
        today: day,
      );
      if (status == ExpiryStatus.expired) {
        expired++;
      } else if (status == ExpiryStatus.expiring) {
        expiring++;
      }
    }

    bool sent = false;
    if (settings.notificationsEnabled && expired + expiring > 0) {
      await notifier.showDigest(expired: expired, expiring: expiring);
      sent = true;
    }

    await settings.setLastCheckDate(day);
    return sent;
  }
}

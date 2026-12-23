/// How urgent a product is.
enum ExpiryStatus { expired, expiring, fresh }

/// Date helpers shared by the UI and the daily reminder logic.
class ExpiryUtils {
  ExpiryUtils._();

  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Whole days between [today] and [expiry]. Negative when already expired.
  static int daysLeft(DateTime expiry, {DateTime? today}) {
    return _dateOnly(expiry)
        .difference(_dateOnly(today ?? DateTime.now()))
        .inDays;
  }

  static ExpiryStatus statusFor(
    DateTime expiry, {
    int leadDays = 7,
    DateTime? today,
  }) {
    final int days = daysLeft(expiry, today: today);
    if (days < 0) return ExpiryStatus.expired;
    if (days <= leadDays) return ExpiryStatus.expiring;
    return ExpiryStatus.fresh;
  }

  /// e.g. `25 Dec 2026`.
  static String formatDate(DateTime d) {
    final String day = d.day.toString().padLeft(2, '0');
    return '$day ${_months[d.month - 1]} ${d.year}';
  }

  /// Short human label, e.g. `2 days left`, `Expires today`, `Expired 3d ago`.
  static String label(
    DateTime expiry, {
    int leadDays = 7,
    DateTime? today,
  }) {
    final int days = daysLeft(expiry, today: today);
    if (days < 0) return 'Expired ${-days}d ago';
    if (days == 0) return 'Expires today';
    if (days == 1) return '1 day left';
    return '$days days left';
  }
}

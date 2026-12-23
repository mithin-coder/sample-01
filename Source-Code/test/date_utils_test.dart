import 'package:flutter_test/flutter_test.dart';

import 'package:expiry_alert/core/utils/date_utils.dart';

void main() {
  final DateTime today = DateTime(2026, 12, 23, 15, 30);

  group('daysLeft', () {
    test('same day is zero regardless of time', () {
      expect(ExpiryUtils.daysLeft(DateTime(2026, 12, 23, 23), today: today), 0);
    });

    test('future date', () {
      expect(ExpiryUtils.daysLeft(DateTime(2026, 12, 26), today: today), 3);
    });

    test('past date is negative', () {
      expect(ExpiryUtils.daysLeft(DateTime(2026, 12, 20), today: today), -3);
    });
  });

  group('statusFor', () {
    test('past date is expired', () {
      expect(
        ExpiryUtils.statusFor(DateTime(2026, 12, 22), today: today),
        ExpiryStatus.expired,
      );
    });

    test('today is expiring', () {
      expect(
        ExpiryUtils.statusFor(DateTime(2026, 12, 23), today: today),
        ExpiryStatus.expiring,
      );
    });

    test('exactly at the lead time is expiring', () {
      expect(
        ExpiryUtils.statusFor(DateTime(2026, 12, 30), today: today),
        ExpiryStatus.expiring,
      );
    });

    test('beyond the lead time is fresh', () {
      expect(
        ExpiryUtils.statusFor(DateTime(2026, 12, 31), today: today),
        ExpiryStatus.fresh,
      );
    });

    test('respects a custom lead time', () {
      expect(
        ExpiryUtils.statusFor(DateTime(2026, 12, 28), leadDays: 3, today: today),
        ExpiryStatus.fresh,
      );
    });
  });

  group('formatDate', () {
    test('formats as dd MMM yyyy', () {
      expect(ExpiryUtils.formatDate(DateTime(2026, 12, 25)), '25 Dec 2026');
      expect(ExpiryUtils.formatDate(DateTime(2027, 1, 5)), '05 Jan 2027');
    });
  });

  group('label', () {
    test('expired', () {
      expect(ExpiryUtils.label(DateTime(2026, 12, 20), today: today),
          'Expired 3d ago');
    });
    test('today', () {
      expect(ExpiryUtils.label(DateTime(2026, 12, 23), today: today),
          'Expires today');
    });
    test('one day', () {
      expect(ExpiryUtils.label(DateTime(2026, 12, 24), today: today),
          '1 day left');
    });
    test('many days', () {
      expect(ExpiryUtils.label(DateTime(2026, 12, 26), today: today),
          '3 days left');
    });
  });
}

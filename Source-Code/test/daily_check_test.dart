import 'package:flutter_test/flutter_test.dart';

import 'package:expiry_alert/core/services/daily_check.dart';
import 'package:expiry_alert/core/services/expiry_notifier.dart';
import 'package:expiry_alert/data/models/product.dart';
import 'package:expiry_alert/data/repositories/in_memory_product_repository.dart';
import 'package:expiry_alert/data/repositories/settings_store.dart';

class _RecordingNotifier implements ExpiryNotifier {
  final List<(int, int)> digests = <(int, int)>[];

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> showDigest({required int expired, required int expiring}) async {
    digests.add((expired, expiring));
  }
}

void main() {
  final DateTime today = DateTime(2026, 12, 23, 10);

  Product product(String name, int days) => Product(
        id: name,
        name: name,
        expiryDate: today.add(Duration(days: days)),
        createdAt: today,
      );

  test('sends one digest per day with expired and expiring counts', () async {
    final InMemoryProductRepository repo = InMemoryProductRepository(
      <Product>[
        product('expired', -2),
        product('today', 0),
        product('soon', 3),
        product('fresh', 30),
      ],
    );
    final InMemorySettingsStore settings = InMemorySettingsStore(leadDays: 7);
    final _RecordingNotifier notifier = _RecordingNotifier();
    final DailyCheck check = DailyCheck(
      repository: repo,
      settings: settings,
      notifier: notifier,
    );

    expect(await check.runIfNeeded(now: today), isTrue);
    expect(notifier.digests, <(int, int)>[(1, 2)]);

    // Second run on the same day does nothing.
    expect(await check.runIfNeeded(now: today), isFalse);
    expect(notifier.digests.length, 1);
  });

  test('respects disabled notifications but still marks the day', () async {
    final _RecordingNotifier notifier = _RecordingNotifier();
    final InMemorySettingsStore settings =
        InMemorySettingsStore(notificationsEnabled: false);
    final DailyCheck check = DailyCheck(
      repository: InMemoryProductRepository(<Product>[product('expired', -1)]),
      settings: settings,
      notifier: notifier,
    );

    expect(await check.runIfNeeded(now: today), isFalse);
    expect(notifier.digests, isEmpty);
    expect(settings.lastCheckDate, isNotNull);
  });

  test('sends nothing when there is nothing to report', () async {
    final _RecordingNotifier notifier = _RecordingNotifier();
    final DailyCheck check = DailyCheck(
      repository: InMemoryProductRepository(<Product>[product('fresh', 30)]),
      settings: InMemorySettingsStore(),
      notifier: notifier,
    );

    expect(await check.runIfNeeded(now: today), isFalse);
    expect(notifier.digests, isEmpty);
  });
}

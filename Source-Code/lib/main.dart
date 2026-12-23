import 'dart:async';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/daily_check.dart';
import 'core/services/notification_service.dart';
import 'data/local/hive_product_repository.dart';
import 'data/local/hive_settings_store.dart';
import 'data/seed/seed_products.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final Box<dynamic> productBox = await Hive.openBox<dynamic>('products');
  final Box<dynamic> settingsBox = await Hive.openBox<dynamic>('settings');

  final HiveProductRepository repository = HiveProductRepository(productBox);
  await repository.seedIfEmpty(seedProducts());

  final HiveSettingsStore settings = HiveSettingsStore(settingsBox);
  final NotificationService notifier = NotificationService();
  await notifier.init();

  // Once per day: summarise expired / expiring products in one notification.
  // Run after the UI starts so a slow notification never blocks startup.
  final DailyCheck dailyCheck = DailyCheck(
    repository: repository,
    settings: settings,
    notifier: notifier,
  );

  runApp(
    ExpiryAlertApp(
      repository: repository,
      settings: settings,
      notifier: notifier,
    ),
  );

  unawaited(dailyCheck.runIfNeeded());
}

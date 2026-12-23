import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'expiry_notifier.dart';

/// Real notifications via flutter_local_notifications (Android + web).
class NotificationService implements ExpiryNotifier {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'daily_digest',
    'Daily expiry digest',
    channelDescription: 'One summary per day of expiring products',
    importance: Importance.high,
    priority: Priority.high,
  );

  @override
  Future<void> init() async {
    const InitializationSettings settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      web: WebInitializationSettings(),
    );
    try {
      await _plugin.initialize(settings: settings);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final AndroidFlutterLocalNotificationsPlugin? android =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final WebFlutterLocalNotificationsPlugin? web =
          _plugin.resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin>();
      if (web != null) {
        return await web.requestNotificationsPermission() ?? false;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  @override
  Future<void> showDigest({required int expired, required int expiring}) async {
    if (!_ready) return;
    final List<String> parts = <String>[
      if (expired > 0) '$expired expired',
      if (expiring > 0) '$expiring expiring soon',
    ];
    try {
      await _plugin.show(
        id: 1,
        title: 'Expiry Alert',
        body: '${parts.join(' · ')} — check your products',
        notificationDetails: const NotificationDetails(
          android: _androidDetails,
          web: WebNotificationDetails(),
        ),
      );
    } catch (_) {
      // Notifications are best-effort; never crash the app for them.
    }
  }
}

/// Sends the expiry digest to the user.
abstract class ExpiryNotifier {
  Future<void> init();

  Future<bool> requestPermission();

  Future<void> showDigest({required int expired, required int expiring});
}

/// Does nothing; used in tests and on platforms without notifications.
class NoopNotifier implements ExpiryNotifier {
  const NoopNotifier();

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> showDigest({required int expired, required int expiring}) async {}
}

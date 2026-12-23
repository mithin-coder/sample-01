import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';

/// Persisted user preferences and the last daily-check date.
///
/// It is a [ChangeNotifier] so the app can rebuild when the theme (or any other
/// preference) changes.
abstract class SettingsStore extends ChangeNotifier {
  int get leadDays;
  Future<void> setLeadDays(int value);

  bool get notificationsEnabled;
  Future<void> setNotificationsEnabled(bool value);

  ThemeMode get themeMode;
  Future<void> setThemeMode(ThemeMode value);

  DateTime? get lastCheckDate;
  Future<void> setLastCheckDate(DateTime value);
}

/// In-memory settings, used by tests and previews.
class InMemorySettingsStore extends SettingsStore {
  InMemorySettingsStore({
    this.leadDays = AppConstants.defaultLeadDays,
    this.notificationsEnabled = true,
    this.themeMode = ThemeMode.system,
    this.lastCheckDate,
  });

  @override
  int leadDays;

  @override
  bool notificationsEnabled;

  @override
  ThemeMode themeMode;

  @override
  DateTime? lastCheckDate;

  @override
  Future<void> setLeadDays(int value) async {
    leadDays = value;
    notifyListeners();
  }

  @override
  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled = value;
    notifyListeners();
  }

  @override
  Future<void> setThemeMode(ThemeMode value) async {
    themeMode = value;
    notifyListeners();
  }

  @override
  Future<void> setLastCheckDate(DateTime value) async {
    lastCheckDate = value;
    notifyListeners();
  }
}

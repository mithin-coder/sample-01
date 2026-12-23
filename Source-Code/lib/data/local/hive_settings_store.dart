import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../repositories/settings_store.dart';

/// Hive-backed settings, stored as simple key/value pairs.
class HiveSettingsStore extends SettingsStore {
  HiveSettingsStore(this._box);

  final Box<dynamic> _box;

  static const String _kLeadDays = 'leadDays';
  static const String _kNotifications = 'notificationsEnabled';
  static const String _kLastCheck = 'lastCheckDate';
  static const String _kTheme = 'themeMode';

  @override
  int get leadDays =>
      (_box.get(_kLeadDays) as int?) ?? AppConstants.defaultLeadDays;

  @override
  Future<void> setLeadDays(int value) async {
    await _box.put(_kLeadDays, value);
    notifyListeners();
  }

  @override
  bool get notificationsEnabled =>
      (_box.get(_kNotifications) as bool?) ?? true;

  @override
  Future<void> setNotificationsEnabled(bool value) async {
    await _box.put(_kNotifications, value);
    notifyListeners();
  }

  @override
  ThemeMode get themeMode {
    final String? name = _box.get(_kTheme) as String?;
    return ThemeMode.values.firstWhere(
      (ThemeMode m) => m.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  @override
  Future<void> setThemeMode(ThemeMode value) async {
    await _box.put(_kTheme, value.name);
    notifyListeners();
  }

  @override
  DateTime? get lastCheckDate {
    final String? raw = _box.get(_kLastCheck) as String?;
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> setLastCheckDate(DateTime value) async {
    await _box.put(_kLastCheck, value.toIso8601String());
    notifyListeners();
  }
}

# Source-Code/

The Expiry Alert Flutter application. All `flutter` commands run from here.
See the [project README](../README.md) for the full description.

```powershell
flutter pub get
flutter run                         # Android device / emulator
flutter run -d edge                 # quick web preview
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

## Code layout (`lib/`)

```
main.dart            app entry: Hive init, daily check, runApp
app.dart             MaterialApp, theme mode, shell
core/
  constants.dart     app name, version, default lead days
  theme/             Material 3 light + dark themes
  utils/             expiry date logic, category icons
  services/          daily check, notification service
data/
  models/            Product, Category
  repositories/      ProductRepository, SettingsStore (+ in-memory versions)
  local/             Hive implementations
  seed/              sample products for first run
features/
  dashboard/         daily summary + attention list
  products/          list, search, filters, add/edit form
  scan/              barcode scanner
  reminders/         grouped reminders + controls
  settings/          theme, lead time, data
widgets/             app shell, expiry badge, empty state
```

## Tests (`test/`)

- `product_model_test.dart` - serialisation and `copyWith`
- `date_utils_test.dart` - days left, status, labels
- `daily_check_test.dart` - one digest per day, respects settings
- `widget_test.dart` - navigation, search, add/edit, reminders, dashboard, settings

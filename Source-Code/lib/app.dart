import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/services/expiry_notifier.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/product_repository.dart';
import 'data/repositories/settings_store.dart';
import 'widgets/app_scaffold.dart';

/// Root widget of Expiry Alert.
class ExpiryAlertApp extends StatelessWidget {
  const ExpiryAlertApp({
    super.key,
    required this.repository,
    required this.settings,
    required this.notifier,
  });

  final ProductRepository repository;
  final SettingsStore settings;
  final ExpiryNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          home: AppScaffold(
            repository: repository,
            settings: settings,
            notifier: notifier,
          ),
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/product_repository.dart';
import 'widgets/app_scaffold.dart';

/// Root widget of Expiry Alert.
class ExpiryAlertApp extends StatelessWidget {
  const ExpiryAlertApp({super.key, required this.repository});

  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: AppScaffold(repository: repository),
    );
  }
}

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/local/hive_product_repository.dart';
import 'data/seed/seed_products.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final Box<dynamic> box = await Hive.openBox<dynamic>('products');
  final HiveProductRepository repository = HiveProductRepository(box);
  await repository.seedIfEmpty(seedProducts());
  runApp(ExpiryAlertApp(repository: repository));
}

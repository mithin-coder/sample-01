import 'package:hive_ce/hive.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';

/// Offline-first persistence backed by a Hive box of plain maps.
///
/// Storing maps (instead of generated adapters) keeps the project free of
/// code generation while staying type-safe at the model boundary.
class HiveProductRepository implements ProductRepository {
  HiveProductRepository(this._box);

  final Box<dynamic> _box;

  @override
  Future<List<Product>> getAll() async {
    final List<Product> list = _box.values
        .map((dynamic v) => Product.fromMap(v as Map<dynamic, dynamic>))
        .toList()
      ..sort((Product a, Product b) => a.expiryDate.compareTo(b.expiryDate));
    return list;
  }

  @override
  Future<Product?> getById(String id) async {
    final dynamic raw = _box.get(id);
    return raw == null ? null : Product.fromMap(raw as Map<dynamic, dynamic>);
  }

  @override
  Future<void> save(Product product) => _box.put(product.id, product.toMap());

  @override
  Future<void> delete(String id) => _box.delete(id);

  @override
  Future<void> deleteAll() => _box.clear();

  @override
  Future<void> seedIfEmpty(List<Product> seeds) async {
    if (_box.isNotEmpty) return;
    for (final Product p in seeds) {
      await _box.put(p.id, p.toMap());
    }
  }
}

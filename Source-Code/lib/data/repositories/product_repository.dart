import '../models/product.dart';

/// Storage-agnostic access to the tracked products.
abstract class ProductRepository {
  /// All products, sorted by soonest expiry.
  Future<List<Product>> getAll();

  Future<Product?> getById(String id);

  Future<void> save(Product product);

  Future<void> delete(String id);

  /// Removes every stored product.
  Future<void> deleteAll();

  /// Inserts [seeds] only when the store is empty (first run).
  Future<void> seedIfEmpty(List<Product> seeds);
}

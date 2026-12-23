import '../models/product.dart';
import 'product_repository.dart';

/// Simple in-memory implementation, used by widget tests and previews.
class InMemoryProductRepository implements ProductRepository {
  InMemoryProductRepository([Iterable<Product> initial = const <Product>[]])
      : _items = <String, Product>{
          for (final Product p in initial) p.id: p,
        };

  final Map<String, Product> _items;

  @override
  Future<List<Product>> getAll() async {
    final List<Product> list = _items.values.toList()
      ..sort((Product a, Product b) => a.expiryDate.compareTo(b.expiryDate));
    return list;
  }

  @override
  Future<Product?> getById(String id) async => _items[id];

  @override
  Future<void> save(Product product) async {
    _items[product.id] = product;
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
  }

  @override
  Future<void> deleteAll() async {
    _items.clear();
  }

  @override
  Future<void> seedIfEmpty(List<Product> seeds) async {
    if (_items.isNotEmpty) return;
    for (final Product p in seeds) {
      _items[p.id] = p;
    }
  }
}

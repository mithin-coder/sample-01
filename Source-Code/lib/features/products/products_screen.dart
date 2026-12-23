import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expiry_badge.dart';

/// The product list. Search, filters and the add/edit form arrive in M3.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.repository});

  final ProductRepository repository;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final Future<List<Product>> _future = widget.repository.getAll();

  IconData _iconFor(Category category) => switch (category) {
        Category.food => Icons.restaurant_outlined,
        Category.medicine => Icons.medication_outlined,
        Category.cosmetic => Icons.spa_outlined,
        Category.other => Icons.category_outlined,
      };

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _future,
      builder: (BuildContext context, AsyncSnapshot<List<Product>> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final List<Product> products = snapshot.data ?? <Product>[];
        if (products.isEmpty) {
          return const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No products yet',
            message: 'Scan a product or add one manually to start tracking expiry.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: products.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (BuildContext context, int i) {
            final Product p = products[i];
            return Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(child: Icon(_iconFor(p.category))),
                title: Text(p.name),
                subtitle: Text(
                  '${p.category.label} · ${ExpiryUtils.formatDate(p.expiryDate)}',
                ),
                trailing: ExpiryBadge(
                  status: ExpiryUtils.statusFor(p.expiryDate),
                  label: ExpiryUtils.label(p.expiryDate),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

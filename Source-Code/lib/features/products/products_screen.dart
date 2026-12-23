import 'package:material_ui/material_ui.dart';

import '../../widgets/empty_state.dart';

/// The product list with search and category filters (built in M3).
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.inventory_2_outlined,
      title: 'No products yet',
      message: 'Scan a product or add one manually to start tracking expiry.',
    );
  }
}

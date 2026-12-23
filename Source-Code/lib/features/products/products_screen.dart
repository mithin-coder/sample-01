import 'package:material_ui/material_ui.dart';

import '../../core/utils/category_icons.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/expiry_badge.dart';
import 'product_form_screen.dart';

/// The product list with search, category filters and add/edit access.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, required this.repository});

  final ProductRepository repository;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _search = TextEditingController();
  Category? _filter;
  List<Product>? _products;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final List<Product> items = await widget.repository.getAll();
    if (!mounted) return;
    setState(() {
      _products = items;
      _loading = false;
    });
  }

  Future<void> _openForm([Product? product]) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ProductFormScreen(
          repository: widget.repository,
          product: product,
        ),
      ),
    );
    if (changed == true) {
      setState(() => _loading = true);
      await _load();
    }
  }

  List<Product> _visible(List<Product> all) {
    final String q = _search.text.trim().toLowerCase();
    return all.where((Product p) {
      final bool matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          (p.barcode?.contains(q) ?? false);
      final bool matchesCategory = _filter == null || p.category == _filter;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final List<Product> all = _products ?? <Product>[];
    final List<Product> visible = _visible(all);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search products…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Clear search',
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _openForm(),
                tooltip: 'Add product',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: <Widget>[
              ChoiceChip(
                label: const Text('All'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final Category c in Category.values) ...<Widget>[
                const SizedBox(width: 8),
                ChoiceChip(
                  avatar: Icon(iconForCategory(c), size: 18),
                  label: Text(c.label),
                  selected: _filter == c,
                  onSelected: (_) => setState(() => _filter = c),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? EmptyState(
                  icon: all.isEmpty
                      ? Icons.inventory_2_outlined
                      : Icons.search_off,
                  title: all.isEmpty ? 'No products yet' : 'No matches',
                  message: all.isEmpty
                      ? 'Scan a product or add one manually to start tracking expiry.'
                      : 'Try another search or category filter.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int i) {
                    final Product p = visible[i];
                    return Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(iconForCategory(p.category)),
                        ),
                        title: Text(p.name),
                        subtitle: Text(
                          '${p.category.label} · ${ExpiryUtils.formatDate(p.expiryDate)}',
                        ),
                        trailing: ExpiryBadge(
                          status: ExpiryUtils.statusFor(p.expiryDate),
                          label: ExpiryUtils.label(p.expiryDate),
                        ),
                        onTap: () => _openForm(p),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

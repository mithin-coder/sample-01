import 'package:uuid/uuid.dart';

import '../models/category.dart';
import '../models/product.dart';

/// A handful of sample products so a fresh install is not empty.
///
/// [now] is injectable so tests are deterministic.
List<Product> seedProducts({DateTime? now}) {
  const Uuid uuid = Uuid();
  final DateTime today = now ?? DateTime.now();
  DateTime at(int days) => DateTime(today.year, today.month, today.day).add(Duration(days: days));

  Product make(String name, Category category, int days) {
    return Product(
      id: uuid.v4(),
      name: name,
      category: category,
      expiryDate: at(days),
      createdAt: today,
    );
  }

  return <Product>[
    make('Milk', Category.food, 2),
    make('Paracetamol', Category.medicine, 5),
    make('Yogurt', Category.food, -2),
    make('Bread', Category.food, 12),
    make('Shampoo', Category.cosmetic, 90),
  ];
}

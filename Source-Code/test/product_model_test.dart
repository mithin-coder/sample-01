import 'package:flutter_test/flutter_test.dart';

import 'package:expiry_alert/data/models/category.dart';
import 'package:expiry_alert/data/models/product.dart';

void main() {
  final Product product = Product(
    id: 'abc',
    name: 'Milk',
    barcode: '8901234567890',
    category: Category.food,
    expiryDate: DateTime(2026, 12, 25),
    quantity: 2,
    notes: 'opened',
    createdAt: DateTime(2026, 12, 18),
    notifiedAt: DateTime(2026, 12, 20),
  );

  test('toMap / fromMap round-trips every field', () {
    final Product copy = Product.fromMap(product.toMap());

    expect(copy.id, product.id);
    expect(copy.name, product.name);
    expect(copy.barcode, product.barcode);
    expect(copy.category, product.category);
    expect(copy.expiryDate, product.expiryDate);
    expect(copy.quantity, product.quantity);
    expect(copy.notes, product.notes);
    expect(copy.createdAt, product.createdAt);
    expect(copy.notifiedAt, product.notifiedAt);
  });

  test('fromMap handles an unknown category and a missing notifiedAt', () {
    final Map<String, dynamic> map = product.toMap()
      ..['category'] = 'bogus'
      ..['notifiedAt'] = null;

    final Product copy = Product.fromMap(map);

    expect(copy.category, Category.other);
    expect(copy.notifiedAt, isNull);
  });

  test('copyWith keeps id and createdAt and overrides the rest', () {
    final Product copy = product.copyWith(name: 'Oat milk', quantity: 3);

    expect(copy.id, product.id);
    expect(copy.createdAt, product.createdAt);
    expect(copy.name, 'Oat milk');
    expect(copy.quantity, 3);
    expect(copy.category, product.category);
  });

  test('category fromName falls back to other', () {
    expect(Category.fromName('food'), Category.food);
    expect(Category.fromName(null), Category.other);
    expect(Category.fromName('nope'), Category.other);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expiry_alert/app.dart';
import 'package:expiry_alert/data/models/category.dart';
import 'package:expiry_alert/data/models/product.dart';
import 'package:expiry_alert/data/repositories/in_memory_product_repository.dart';
import 'package:expiry_alert/widgets/expiry_badge.dart';

Product _sample() {
  final DateTime now = DateTime.now();
  return Product(
    id: 'p1',
    name: 'Milk',
    category: Category.food,
    expiryDate: now.add(const Duration(days: 2)),
    createdAt: now,
  );
}

void main() {
  testWidgets('app shell starts on the dashboard with bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ExpiryAlertApp(repository: InMemoryProductRepository()),
    );

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('products tab lists stored products',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ExpiryAlertApp(
        repository: InMemoryProductRepository(<Product>[_sample()]),
      ),
    );

    await tester.tap(find.text('Products').last);
    await tester.pumpAndSettle();

    expect(find.text('Milk'), findsOneWidget);
    expect(find.textContaining('Food'), findsOneWidget);
    expect(find.byType(ExpiryBadge), findsOneWidget);
  });

  testWidgets('products tab shows an empty state when nothing is stored',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ExpiryAlertApp(repository: InMemoryProductRepository()),
    );

    await tester.tap(find.text('Products').last);
    await tester.pumpAndSettle();

    expect(find.text('No products yet'), findsOneWidget);
  });
}

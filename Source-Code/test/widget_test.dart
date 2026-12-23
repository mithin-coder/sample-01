import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expiry_alert/app.dart';
import 'package:expiry_alert/core/services/expiry_notifier.dart';
import 'package:expiry_alert/data/models/category.dart';
import 'package:expiry_alert/data/models/product.dart';
import 'package:expiry_alert/data/repositories/in_memory_product_repository.dart';
import 'package:expiry_alert/data/repositories/product_repository.dart';
import 'package:expiry_alert/data/repositories/settings_store.dart';
import 'package:expiry_alert/widgets/expiry_badge.dart';

Widget _app(ProductRepository repository, {SettingsStore? settings}) {
  return ExpiryAlertApp(
    repository: repository,
    settings: settings ?? InMemorySettingsStore(),
    notifier: const NoopNotifier(),
  );
}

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

Product _product(String name, int days) {
  final DateTime now = DateTime.now();
  return Product(
    id: name,
    name: name,
    expiryDate: now.add(Duration(days: days)),
    createdAt: now,
  );
}

Future<void> _openProducts(WidgetTester tester) async {
  await tester.tap(find.text('Products').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('app shell starts on the dashboard with bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(InMemoryProductRepository()));

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('products tab lists stored products',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(InMemoryProductRepository(<Product>[_sample()])),
    );

    await _openProducts(tester);

    expect(find.text('Milk'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.textContaining('Food'),
      ),
      findsOneWidget,
    );
    expect(find.byType(ExpiryBadge), findsOneWidget);
  });

  testWidgets('products tab shows an empty state when nothing is stored',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(InMemoryProductRepository()));

    await _openProducts(tester);

    expect(find.text('No products yet'), findsOneWidget);
  });

  testWidgets('search filters the product list',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(InMemoryProductRepository(<Product>[
        _sample(),
        _product('Bread', 5),
      ])),
    );

    await _openProducts(tester);
    await tester.enterText(find.byType(TextField).first, 'Milk');
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(ListTile), matching: find.text('Milk')),
      findsOneWidget,
    );
    expect(find.text('Bread'), findsNothing);
  });

  testWidgets('can add a product through the form',
      (WidgetTester tester) async {
    await tester.pumpWidget(_app(InMemoryProductRepository()));

    await _openProducts(tester);
    await tester.tap(find.byTooltip('Add product'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Butter');
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();

    expect(find.text('Butter'), findsOneWidget);
  });

  testWidgets('editing a product updates it in place',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(InMemoryProductRepository(<Product>[_sample()])),
    );

    await _openProducts(tester);
    await tester.tap(find.text('Milk'));
    await tester.pumpAndSettle();

    expect(find.text('Edit product'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Oat milk');
    await tester.tap(find.text('Save product'));
    await tester.pumpAndSettle();

    expect(find.text('Oat milk'), findsOneWidget);
    expect(find.text('Milk'), findsNothing);
  });

  testWidgets('reminders tab groups products and shows controls',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(InMemoryProductRepository(<Product>[
        _product('Yogurt', -2),
        _product('Milk', 2),
        _product('Shampoo', 90),
      ])),
    );

    await tester.tap(find.text('Reminders').last);
    await tester.pumpAndSettle();

    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('Expiring soon'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
  });

  testWidgets('dashboard shows the status summary and needs-attention list',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(InMemoryProductRepository(<Product>[
        _product('Yogurt', -2),
        _product('Milk', 2),
        _product('Shampoo', 90),
      ])),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fresh'), findsOneWidget);
    expect(find.text('Soon'), findsOneWidget);
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('Needs attention'), findsOneWidget);
  });

  testWidgets('settings switches the theme', (WidgetTester tester) async {
    final InMemorySettingsStore settings = InMemorySettingsStore();
    await tester.pumpWidget(
      _app(InMemoryProductRepository(), settings: settings),
    );

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(settings.themeMode, ThemeMode.dark);
  });

  testWidgets('settings can clear all products',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(InMemoryProductRepository(<Product>[_sample()])),
    );

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear all products…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Products').last);
    await tester.pumpAndSettle();
    expect(find.text('No products yet'), findsOneWidget);
  });
}

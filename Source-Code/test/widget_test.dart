import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expiry_alert/app.dart';

void main() {
  testWidgets('app shell starts on the dashboard with bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ExpiryAlertApp());

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('tapping a destination switches the screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ExpiryAlertApp());

    await tester.tap(find.text('Products').last);
    await tester.pumpAndSettle();

    expect(find.text('No products yet'), findsOneWidget);
  });
}

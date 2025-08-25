import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tailoring_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Tailoring App Integration Tests', () {
    testWidgets('App launches successfully', (WidgetTester tester) async {
      // Load the app
      app.main();
      await tester.pumpAndSettle();

      // Wait for the app to load and verify main elements are present
      expect(find.text('Tailoring Shop Management'), findsOneWidget);
    });

    testWidgets('Login as shop owner works', (WidgetTester tester) async {
      // Load the app
      app.main();
      await tester.pumpAndSettle();

      // Look for shop owner login button and tap it
      final shopOwnerButton = find.text('Shop Owner');
      await tester.tap(shopOwnerButton);
      await tester.pumpAndSettle();

      // Wait for dashboard to load
      expect(find.text('Dashboard'), findsOneWidget);
    });

    testWidgets('Navigate to employee management', (WidgetTester tester) async {
      // Load the app
      app.main();
      await tester.pumpAndSettle();

      // First login as shop owner
      final shopOwnerButton = find.text('Shop Owner');
      await tester.tap(shopOwnerButton);
      await tester.pumpAndSettle();

      // Look for employee management card and tap it
      final employeeCard = find.text('Employee Mgmt');
      await tester.tap(employeeCard);
      await tester.pumpAndSettle();

      // Verify employee list screen loads
      expect(find.text('Employee Management'), findsOneWidget);
    });

    testWidgets('Employee list functionality', (WidgetTester tester) async {
      // Load the app
      app.main();
      await tester.pumpAndSettle();

      // First login as shop owner
      final shopOwnerButton = find.text('Shop Owner');
      await tester.tap(shopOwnerButton);
      await tester.pumpAndSettle();

      // Navigate to employee management
      final employeeCard = find.text('Employee Mgmt');
      await tester.tap(employeeCard);
      await tester.pumpAndSettle();

      // Check if add employee button is present
      final addButton = find.byKey(const Key('add_employee_button'));
      expect(addButton, findsOneWidget);

      // Check if search functionality works
      final searchField = find.byKey(const Key('search_field'));
      expect(searchField, findsOneWidget);
      await tester.tap(searchField);
      await tester.enterText(searchField, 'test');
      await tester.pumpAndSettle();
    });

    testWidgets('Navigation between screens', (WidgetTester tester) async {
      // Load the app
      app.main();
      await tester.pumpAndSettle();

      // First login as shop owner
      final shopOwnerButton = find.text('Shop Owner');
      await tester.tap(shopOwnerButton);
      await tester.pumpAndSettle();

      // Test navigation to different tabs
      final productsTab = find.text('Products');
      await tester.tap(productsTab);
      await tester.pumpAndSettle();
      expect(find.text('Product Catalog'), findsOneWidget);

      final ordersTab = find.text('Orders');
      await tester.tap(ordersTab);
      await tester.pumpAndSettle();
      expect(find.text('Order History'), findsOneWidget);

      final profileTab = find.text('Profile');
      await tester.tap(profileTab);
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsOneWidget);
    });
  });
}
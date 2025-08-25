import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:tailoring_app/providers/auth_provider.dart';
import 'package:tailoring_app/providers/employee_provider.dart';
import 'package:tailoring_app/providers/theme_provider.dart';
import 'package:tailoring_app/screens/employee/employee_list_screen.dart';
import 'package:tailoring_app/screens/home/home_screen.dart';

// Integration test for employee management workflow
void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock Firebase initialization
  await Firebase.initializeApp();

  group('Employee Management Integration Tests', () {
    testWidgets('Employee List Screen loads for shop owner', (WidgetTester tester) async {
      final authProvider = AuthProvider();
      final employeeProvider = EmployeeProvider();
      final themeProvider = ThemeProvider();

      // Set up shop owner authentication
      await authProvider.demoLoginAsShopOwner();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: authProvider),
            ChangeNotifierProvider.value(value: employeeProvider),
            ChangeNotifierProvider.value(value: themeProvider),
          ],
          child: const MaterialApp(
            home: EmployeeListScreen(),
          ),
        ),
      );

      // Wait for the screen to load
      await tester.pumpAndSettle();

      // Verify that the screen loads without errors
      expect(find.text('Employee Management'), findsOneWidget);

      // Check for key UI elements
      expect(find.byIcon(Icons.person_add), findsOneWidget); // Add employee button
      expect(find.byIcon(Icons.analytics), findsOneWidget); // Performance dashboard button
    });

    testWidgets('Employee provider integration works', (WidgetTester tester) async {
      final employeeProvider = EmployeeProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: employeeProvider,
          child: const MaterialApp(
            home: Scaffold(
              body: Center(
                child: Text('Test App'),
              ),
            ),
          ),
        ),
      );

      // Test that provider can be accessed
      await employeeProvider.loadEmployees();

      // Wait for async operations
      await tester.pumpAndSettle();

      // Provider should not be in loading state after operation
      expect(employeeProvider.isLoading, false);
    });

    testWidgets('Navigation to employee management works', (WidgetTester tester) async {
      final authProvider = AuthProvider();
      final employeeProvider = EmployeeProvider();
      final themeProvider = ThemeProvider();

      // Set up shop owner authentication
      await authProvider.demoLoginAsShopOwner();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: authProvider),
            ChangeNotifierProvider.value(value: employeeProvider),
            ChangeNotifierProvider.value(value: themeProvider),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      // Wait for the home screen to load
      await tester.pumpAndSettle();

      // Look for employee management card and tap it
      final employeeCard = find.text('Employee Mgmt');
      expect(employeeCard, findsOneWidget);

      await tester.tap(employeeCard);
      await tester.pumpAndSettle();

      // Should navigate to employee list screen
      expect(find.text('Employee Management'), findsOneWidget);
    });

    testWidgets('Role-based access control works', (WidgetTester tester) async {
      final authProvider = AuthProvider();
      final employeeProvider = EmployeeProvider();
      final themeProvider = ThemeProvider();

      // Test with customer role (should not have access)
      await authProvider.demoLoginAsCustomer();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: authProvider),
            ChangeNotifierProvider.value(value: employeeProvider),
            ChangeNotifierProvider.value(value: themeProvider),
          ],
          child: const MaterialApp(
            home: EmployeeListScreen(),
          ),
        ),
      );

      // Wait for the screen to potentially load or show access denied
      await tester.pumpAndSettle();

      // Customer should not have access to employee management
      // The screen should either not load or show access denied
      // This depends on how the role-based guard is implemented
      expect(find.text('Employee Management'), findsNothing);
    });
  });
}
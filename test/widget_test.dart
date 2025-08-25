import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tailoring_app/main.dart';
import 'package:tailoring_app/providers/auth_provider.dart';
import 'package:tailoring_app/providers/employee_provider.dart';
import 'package:tailoring_app/providers/theme_provider.dart';

// Mock Firebase initialization for testing
void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock Firebase initialization
  await Firebase.initializeApp();

  group('Tailoring App Widget Tests', () {
    testWidgets('App initializes correctly', (WidgetTester tester) async {
      // Build the app and trigger a frame
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => EmployeeProvider()),
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ],
          child: const MyApp(),
        ),
      );

      // Wait for the app to settle
      await tester.pumpAndSettle();

      // Verify that the app shows the login screen initially (since no user is authenticated)
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('Demo login as shop owner works', (WidgetTester tester) async {
      final authProvider = AuthProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: authProvider,
          child: const MaterialApp(home: Scaffold()),
        ),
      );

      // Test demo login functionality
      await authProvider.demoLoginAsShopOwner();

      // Wait for state changes
      await tester.pumpAndSettle();

      // Verify shop owner login state
      expect(authProvider.isAuthenticated, true);
      expect(authProvider.isShopOwnerOrAdmin, true);
    });

    testWidgets('Employee provider loads data', (WidgetTester tester) async {
      final employeeProvider = EmployeeProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: employeeProvider,
          child: const MaterialApp(home: Scaffold()),
        ),
      );

      // Test loading employees
      await employeeProvider.loadEmployees();

      // Wait for async operation
      await tester.pumpAndSettle();

      // Verify provider state (may be empty in test environment)
      expect(employeeProvider.isLoading, false);
    });
  });
}

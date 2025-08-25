import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'lib/firebase_options.dart';
import 'lib/services/setup_demo_users.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print('🚀 Testing Demo Users Setup...');
  print('=' * 50);

  // Test the setup
  final setup = SetupDemoUsers();

  try {
    // Check if demo users exist
    print('🔍 Checking existing demo users...');
    final exist = await setup.demoUsersExist();
    print('Demo users exist: $exist');

    if (!exist) {
      print('🔧 Creating demo users...');
      await setup.createDemoUsers();
    } else {
      print('✅ Demo users already exist');
    }

    print('=' * 50);
    print('🎉 Demo users test completed successfully!');

    // Print demo credentials
    print('\n📋 Demo Credentials:');
    print('Customer: customer@demo.com / password123');
    print('Shop Owner: shop@demo.com / password123');

  } catch (e) {
    print('❌ Error during demo users test: $e');
  }
}

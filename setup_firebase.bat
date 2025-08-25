@echo off
echo ========================================
echo  TAILORING SHOP FIREBASE SETUP SCRIPT
echo ========================================
echo.

echo Step 1: Installing Firebase CLI...
npm install -g firebase-tools

echo.
echo Step 2: Please login to Firebase in your browser...
firebase login

echo.
echo Step 3: Initializing Firebase in your project...
firebase init

echo.
echo Setup complete! Now follow these steps:
echo.
echo 1. Go to Firebase Console: https://console.firebase.google.com
echo 2. Create a new project called "tailoring-shop-app"
echo 3. Enable Authentication (Email/Password)
echo 4. Create Firestore Database
echo 5. Get your Firebase config and add to lib/firebase_options.dart
echo 6. Update pubspec.yaml with Firebase dependencies
echo 7. Update main.dart to initialize Firebase
echo.

pause

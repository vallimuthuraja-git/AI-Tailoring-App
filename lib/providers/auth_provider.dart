import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';


// Mock user class for demo authentication
class MockUser implements User {
  @override
  final String uid;
  @override
  final String? email;
  @override
  final String? displayName;
  @override
  final bool emailVerified;
  final bool isDemo;

  const MockUser({
    required this.uid,
    this.email,
    this.displayName,
    this.emailVerified = true,
    this.isDemo = false,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  

  User? _user;
  UserModel? _userProfile;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  User? get user => _user;
  UserModel? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isEmailVerified => _user?.emailVerified ?? false;
  UserRole get userRole => _userProfile?.role ?? UserRole.customer;
  AuthService get authService => _authService;
  User? get currentUser => _user; // For compatibility with existing code

  // Constructor
  AuthProvider() {
    _initializeAuth();
  }

  // Initialize authentication
  void _initializeAuth() async {
    _user = _authService.currentUser;

    if (_user != null) {
      await _loadUserProfile();
    }

    // Listen to auth state changes
    _authService.authStateChanges.listen((User? user) async {
      _user = user;
      if (user != null) {
        await _loadUserProfile();
      } else {
        _userProfile = null;
      }
      notifyListeners();
    });
  }

  // Load user profile from Firestore
  Future<void> _loadUserProfile() async {
    if (_user != null) {
      try {
        _userProfile = await _authService.getUserProfile(_user!.uid);
        notifyListeners();
      } catch (e) {
        _errorMessage = 'Failed to load user profile';
        notifyListeners();
      }
    }
  }

  // Sign up
  Future<bool> signUp({
    required String email,
    required String password,
    String? displayName,
    String? phoneNumber,
    UserRole role = UserRole.customer,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      UserCredential userCredential = await _authService.signUpWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
        phoneNumber: phoneNumber,
        role: role,
      );

      _user = userCredential.user;
      await _loadUserProfile();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Sign in
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      UserCredential userCredential = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _user = userCredential.user;
      await _loadUserProfile();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _user = null;
      _userProfile = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Send email verification
  Future<bool> sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Check email verification status
  Future<bool> checkEmailVerification() async {
    try {
      bool isVerified = await _authService.isEmailVerified();
      if (_userProfile != null) {
        _userProfile = UserModel(
          id: _userProfile!.id,
          email: _userProfile!.email,
          displayName: _userProfile!.displayName,
          phoneNumber: _userProfile!.phoneNumber,
          photoUrl: _userProfile!.photoUrl,
          role: _userProfile!.role,
          isEmailVerified: isVerified,
          createdAt: _userProfile!.createdAt,
          updatedAt: DateTime.now(),
        );
      }
      notifyListeners();
      return isVerified;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile({
    String? displayName,
    String? phoneNumber,
    String? photoUrl,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.updateUserProfile(
        displayName: displayName,
        phoneNumber: phoneNumber,
        photoUrl: photoUrl,
      );

      // Reload user profile
      await _loadUserProfile();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete account
  Future<bool> deleteAccount() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.deleteAccount();
      _user = null;
      _userProfile = null;
      _errorMessage = null;

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.changePassword(currentPassword, newPassword);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Check if user has required role
  bool hasRole(UserRole requiredRole) {
    return _userProfile?.role == requiredRole;
  }

  // Check if user is shop owner or admin
  bool get isShopOwnerOrAdmin {
    return _userProfile?.role == UserRole.shopOwner || _userProfile?.role == UserRole.admin;
  }

  // Get user display name
  String get displayName {
    return _userProfile?.displayName ?? _user?.displayName ?? 'User';
  }

  // Get user email
  String? get email {
    return _userProfile?.email ?? _user?.email;
  }

  // Get user phone number
  String? get phoneNumber {
    return _userProfile?.phoneNumber ?? _user?.phoneNumber;
  }

  // Get user photo URL
  String? get photoUrl {
    return _userProfile?.photoUrl ?? _user?.photoURL;
  }

  // Demo login methods with fallback to create account if it doesn't exist
  Future<bool> demoLoginAsCustomer() async {
    return await _demoLogin('customer', UserRole.customer);
  }

  Future<bool> demoLoginAsShopOwner() async {
    return await _demoLogin('shopOwner', UserRole.shopOwner);
  }

  Future<bool> demoLoginAsEmployee() async {
    return await _demoLogin('employee', UserRole.employee);
  }

  Future<bool> demoLoginAsTailor() async {
    return await _demoLogin('tailor', UserRole.tailor);
  }

  Future<bool> demoLoginAsCutter() async {
    return await _demoLogin('cutter', UserRole.cutter);
  }

  Future<bool> demoLoginAsFinisher() async {
    return await _demoLogin('finisher', UserRole.finisher);
  }

  Future<bool> _demoLogin(String accountKey, UserRole role) async {
    final account = AuthService.demoAccounts[accountKey]!;
    final email = account['email']!;
    final displayName = account['displayName']!;

    try {
      // Create a mock user session for demo purposes
      _isLoading = true;
      _errorMessage = 'Logging in as demo user...';
      notifyListeners();

      // Create mock user data
      final mockUserId = 'demo_${accountKey}_${DateTime.now().millisecondsSinceEpoch}';

      // Set the user as authenticated with demo data
      _user = MockUser(
        uid: mockUserId,
        email: email,
        displayName: displayName,
        emailVerified: true,
        isDemo: true,
      );

      // Create user profile
      _userProfile = UserModel(
        id: mockUserId,
        email: email,
        displayName: displayName,
        role: role,
        isEmailVerified: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _isLoading = false;
      _errorMessage = 'Demo login successful!';
      notifyListeners();

      // Demo login successful for $displayName ($role)
      return true;

    } catch (e) {
      // Demo login error: $e
      _isLoading = false;
      _errorMessage = 'Demo login failed. Please try again.';
      notifyListeners();
      return false;
    }
  }
}

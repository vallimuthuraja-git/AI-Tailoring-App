import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme_constants.dart';

class ThemeProvider with ChangeNotifier {
  static const String _themeKey = 'selected_theme';
  static const String _isDarkKey = 'is_dark_mode';

  ThemeMode _currentTheme = ThemeMode.light;
  bool _isDarkMode = false;
  bool _isGlassyMode = false;

  ThemeMode get currentTheme => _currentTheme;
  bool get isDarkMode => _isDarkMode;
  bool get isGlassyMode => _isGlassyMode;
  bool get isLightMode => !_isDarkMode;

  ThemeData get currentThemeData {
    if (_isGlassyMode) {
      return AppThemes.glassyTheme(_isDarkMode);
    }
    return _isDarkMode ? AppThemes.darkTheme : AppThemes.lightTheme;
  }

  // Initialize theme from saved preferences or system
  Future<void> initializeTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_themeKey);
    final savedIsDark = prefs.getBool(_isDarkKey) ?? false;

    // If no saved preference, follow device theme
    if (savedTheme == null) {
      _currentTheme = ThemeMode.system;
      _isDarkMode = savedIsDark; // Will be updated by system
      _isGlassyMode = false;
      // Initialized with system theme (no saved preference)
    } else {
      switch (savedTheme) {
        case 'dark':
          _currentTheme = ThemeMode.dark;
          _isDarkMode = true;
          _isGlassyMode = false;
          break;
        case 'glassy':
          _currentTheme = ThemeMode.system;
          _isDarkMode = savedIsDark;
          _isGlassyMode = true;
          break;
        case 'system':
          _currentTheme = ThemeMode.system;
          _isDarkMode = savedIsDark;
          _isGlassyMode = false;
          break;
        default:
          _currentTheme = ThemeMode.light;
          _isDarkMode = false;
          _isGlassyMode = false;
      }
      // Initialized with saved theme: $savedTheme
    }

    notifyListeners();
  }

  // Toggle between light and dark mode
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    _isGlassyMode = false;
    _currentTheme = _isDarkMode ? ThemeMode.dark : ThemeMode.light;

    await _saveThemePreference();
    notifyListeners();
  }

  // Enable glass morphism mode
  Future<void> enableGlassyMode() async {
    _isGlassyMode = true;
    _currentTheme = ThemeMode.system;

    await _saveThemePreference();
    notifyListeners();
  }

  // Switch to light mode
  Future<void> switchToLightMode() async {
    _isDarkMode = false;
    _isGlassyMode = false;
    _currentTheme = ThemeMode.light;

    await _saveThemePreference();
    notifyListeners();
  }

  // Switch to dark mode
  Future<void> switchToDarkMode() async {
    _isDarkMode = true;
    _isGlassyMode = false;
    _currentTheme = ThemeMode.dark;

    await _saveThemePreference();
    notifyListeners();
  }

  // Switch to glass morphism mode
  Future<void> switchToGlassyMode() async {
    _isGlassyMode = true;
    _currentTheme = ThemeMode.system;

    await _saveThemePreference();
    notifyListeners();
  }

  // Follow system theme (default behavior)
  Future<void> followSystemTheme() async {
    _isGlassyMode = false;
    _currentTheme = ThemeMode.system;

    await _saveThemePreference();
    notifyListeners();
  }

  // Save theme preference to shared preferences
  Future<void> _saveThemePreference() async {
    final prefs = await SharedPreferences.getInstance();

    String themeString;
    if (_isGlassyMode) {
      themeString = 'glassy';
    } else if (_currentTheme == ThemeMode.system) {
      themeString = 'system';
    } else {
      themeString = _isDarkMode ? 'dark' : 'light';
    }

    await prefs.setString(_themeKey, themeString);
    await prefs.setBool(_isDarkKey, _isDarkMode);

    // Saved theme preference: $themeString
  }

  // Get theme display name
  String get currentThemeName {
    if (_isGlassyMode) {
      return 'Glassy (${_isDarkMode ? 'Dark' : 'Light'})';
    }
    return _isDarkMode ? 'Dark Mode' : 'Light Mode';
  }

  // Get theme icon
  IconData get currentThemeIcon {
    if (_isGlassyMode) {
      return Icons.blur_on;
    }
    return _isDarkMode ? Icons.dark_mode : Icons.light_mode;
  }
}
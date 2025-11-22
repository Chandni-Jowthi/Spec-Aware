import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider with ChangeNotifier {
  bool _isDarkMode = false;
  String _language = 'en';
  bool _isOnboardingCompleted = false;

  bool get isDarkMode => _isDarkMode;
  String get language => _language;
  bool get isOnboardingCompleted => _isOnboardingCompleted;

  // Initialize app settings
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('dark_mode') ?? false;
    _language = prefs.getString('language') ?? 'en';
    _isOnboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
    notifyListeners();
  }

  // Toggle dark mode
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDarkMode);
    notifyListeners();
  }

  // Set language
  Future<void> setLanguage(String language) async {
    _language = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', language);
    notifyListeners();
  }

  // Complete onboarding
  Future<void> completeOnboarding() async {
    _isOnboardingCompleted = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    notifyListeners();
  }

  // Reset onboarding (for testing)
  Future<void> resetOnboarding() async {
    _isOnboardingCompleted = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', false);
    notifyListeners();
  }
}

// lib/core/shared_prefs_helper.dart
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  static const String _kProfileName = 'profile_name';
  static const String _kProfileEmail = 'profile_email';
  static const String _kProfileUploads = 'profile_uploads';
  static const String _kProfileAnalyses = 'profile_analyses';
  static const String _kDarkMode = 'dark_mode';
  static const String _kPersonalizedAds = 'personalized_ads';
  static const String _kNotificationsEnabled = 'notifications_enabled';
  static const String _kLanguage = 'language';

  // Profile name/email
  static Future<void> setProfileName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfileName, name);
  }

  static Future<String?> getProfileName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kProfileName);
  }

  static Future<void> setProfileEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfileEmail, email);
  }

  static Future<String?> getProfileEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kProfileEmail);
  }

  // Upload & analysis counters
  static Future<int> incrementUploads() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_kProfileUploads) ?? 0;
    final next = current + 1;
    await prefs.setInt(_kProfileUploads, next);
    return next;
  }

  static Future<int> getUploads() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kProfileUploads) ?? 0;
  }

  static Future<int> incrementAnalyses() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_kProfileAnalyses) ?? 0;
    final next = current + 1;
    await prefs.setInt(_kProfileAnalyses, next);
    return next;
  }

  static Future<int> getAnalyses() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kProfileAnalyses) ?? 0;
  }

  // Clear specific profile keys
  static Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kProfileName);
    await prefs.remove(_kProfileEmail);
    await prefs.remove(_kProfileUploads);
    await prefs.remove(_kProfileAnalyses);
  }

  // Dark mode
  static Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, value);
  }

  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kDarkMode) ?? false;
  }

  // Personalized ads
  static Future<void> setPersonalizedAds(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPersonalizedAds, value);
  }

  static Future<bool> getPersonalizedAds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kPersonalizedAds) ?? true;
  }

  // Notifications
  static Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotificationsEnabled, value);
  }

  static Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kNotificationsEnabled) ?? true;
  }

  // Language
  static Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguage, language);
  }

  static Future<String?> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLanguage);
  }

  // Reset counters
  static Future<void> resetCounters() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kProfileUploads, 0);
    await prefs.setInt(_kProfileAnalyses, 0);
  }

  // Clear all preferences
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _sidebarPrefKey = 'sidebar_right';
  static const String _languagePrefKey = 'app_language';

  static Future<bool> getSidebarRight() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sidebarPrefKey) ?? false;
  }

  static Future<void> setSidebarRight(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sidebarPrefKey, value);
  }

  static Future<String?> getLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languagePrefKey);
  }

  static Future<void> setLanguageCode(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languagePrefKey, languageCode);
  }
}

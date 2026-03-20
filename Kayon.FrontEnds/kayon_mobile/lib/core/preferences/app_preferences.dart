import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _sidebarPrefKey = 'sidebar_right';

  static Future<bool> getSidebarRight() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sidebarPrefKey) ?? false;
  }

  static Future<void> setSidebarRight(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sidebarPrefKey, value);
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class PreferenceService {
  static const _themeDarkKey = 'theme_dark_mode';

  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeDarkKey) ?? false;
  }

  static Future<void> setDarkMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeDarkKey, enabled);
  }
}

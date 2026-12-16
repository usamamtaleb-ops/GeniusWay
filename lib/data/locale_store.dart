import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app opens in Arabic until the person picks another language.
const defaultLocale = Locale('ar');

const _key = 'app_language';

/// Reads the saved language. Falls back to [defaultLocale] on any problem.
Future<Locale> loadLocale() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code == 'ar' || code == 'en') return Locale(code!);
  } on Object catch (e) {
    debugPrint('Could not read saved language: $e');
  }
  return defaultLocale;
}

/// Saves the chosen language on the device. Failures are only logged: the
/// app keeps working in the chosen language for this session.
Future<void> saveLocale(Locale locale) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  } on Object catch (e) {
    debugPrint('Could not save language: $e');
  }
}

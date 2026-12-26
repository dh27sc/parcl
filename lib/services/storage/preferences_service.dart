import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _themeKey = 'theme_mode';
  static const _apiKeyKey = 'ship24_api_key';
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static ThemeMode getThemeMode() {
    final value = _prefs.getString(_themeKey);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
  }

  static String getApiKey() {
    return _prefs.getString(_apiKeyKey) ?? '';
  }

  static Future<void> setApiKey(String key) async {
    await _prefs.setString(_apiKeyKey, key);
  }

  static const _notifyKey = 'notifications_enabled';
  static const _askedKey = 'notifications_asked';
  static const _foregroundKey = 'foreground_since';

  /// Delivery notifications, and with them the background checks.
  static bool get notificationsEnabled => _prefs.getBool(_notifyKey) ?? true;

  static Future<void> setNotificationsEnabled(bool on) =>
      _prefs.setBool(_notifyKey, on);

  /// Whether the system permission prompt has been shown once already.
  static bool get notificationsAsked => _prefs.getBool(_askedKey) ?? false;

  static Future<void> setNotificationsAsked() => _prefs.setBool(_askedKey, true);

  /// True while the app is on screen, so the background check can stand
  /// down. Expires after twelve hours in case the app was killed while open.
  static bool get appInForeground {
    final since = _prefs.getInt(_foregroundKey) ?? 0;
    if (since == 0) return false;
    final age = DateTime.now().millisecondsSinceEpoch - since;
    return age >= 0 && age < const Duration(hours: 12).inMilliseconds;
  }

  static Future<void> setAppInForeground(bool on) => _prefs.setInt(
        _foregroundKey,
        on ? DateTime.now().millisecondsSinceEpoch : 0,
      );
}

import 'package:shared_preferences/shared_preferences.dart';

abstract final class CacheKeys {
  static const String languageCode = 'language_code';
  static const String isDarkMode = 'is_dark_mode';
  static const String isOnboardingSeen = 'is_onboarding_seen';
  static const String isLoggedIn = 'is_logged_in';

  static const Set<String> allowList = {
    languageCode,
    isDarkMode,
    isOnboardingSeen,
    isLoggedIn,
  };
}

abstract final class CacheHelper {
  static late SharedPreferencesWithCache _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: CacheKeys.allowList,
      ),
    );
  }

  static String? getLanguageCode() => _prefs.getString(CacheKeys.languageCode);

  static Future<void> setLanguageCode(String code) =>
      _prefs.setString(CacheKeys.languageCode, code);

  static bool? getIsDarkMode() => _prefs.getBool(CacheKeys.isDarkMode);

  static Future<void> setIsDarkMode(bool isDark) =>
      _prefs.setBool(CacheKeys.isDarkMode, isDark);

  /// Whether the user has finished or skipped onboarding before.
  static bool getIsOnboardingSeen() =>
      _prefs.getBool(CacheKeys.isOnboardingSeen) ?? false;

  static Future<void> setOnboardingSeen() =>
      _prefs.setBool(CacheKeys.isOnboardingSeen, true);

  /// Whether the user is logged in.
  static bool getIsLoggedIn() => _prefs.getBool(CacheKeys.isLoggedIn) ?? false;

  static Future<void> setIsLoggedIn(bool isLoggedIn) =>
      _prefs.setBool(CacheKeys.isLoggedIn, isLoggedIn);

  /// Removes every saved setting.
  static Future<void> clear() => _prefs.clear();
}

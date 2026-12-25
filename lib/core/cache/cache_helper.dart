import 'package:shared_preferences/shared_preferences.dart';

abstract final class CacheKeys {
  static const String languageCode = 'language_code';
  static const String isDarkMode = 'is_dark_mode';
  static const String isOnboardingSeen = 'is_onboarding_seen';
  static const String userData = 'user_data';

  /// The email / phone used to log in, kept after logout for "forgot
  /// password".
  static const String lastContacts = 'last_contacts';

  /// The user turned on biometric login on this phone (its token is in
  /// the biometric vault).
  static const String biometricEnabled = 'biometric_enabled';

  static const String codings = 'codings';

  static const Set<String> allowList = {
    languageCode,
    isDarkMode,
    isOnboardingSeen,
    userData,
    lastContacts,
    biometricEnabled,
    codings,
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

  /// The logged-in user as JSON, or null when logged out. A saved user means
  /// logged in. AuthRepository turns it into a UserData.
  static String? getUserData() => _prefs.getString(CacheKeys.userData);

  static Future<void> setUserData(String json) =>
      _prefs.setString(CacheKeys.userData, json);

  static Future<void> removeUserData() => _prefs.remove(CacheKeys.userData);

  /// The contacts of the last user to log in, as JSON (most recent first).
  /// Not removed on logout: "forgot password" offers them, masked.
  static String? getLastContacts() => _prefs.getString(CacheKeys.lastContacts);

  static bool getBiometricEnabled() =>
      _prefs.getBool(CacheKeys.biometricEnabled) ?? false;

  static Future<void> setBiometricEnabled(bool enabled) =>
      _prefs.setBool(CacheKeys.biometricEnabled, enabled);

  static Future<void> setLastContacts(String json) =>
      _prefs.setString(CacheKeys.lastContacts, json);

  static String? getCodings() => _prefs.getString(CacheKeys.codings);

  static Future<void> setCodings(String json) =>
      _prefs.setString(CacheKeys.codings, json);

  /// Removes every saved setting.
  static Future<void> clear() => _prefs.clear();
}

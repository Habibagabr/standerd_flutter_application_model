import 'package:flutter/material.dart';

import '../../../core/cache/cache_helper.dart';
import '../../../core/extensions/navigation_extension.dart';
import '../../../core/routes/app_routes.dart';

/// Saves the login state and moves to the right screen. There is no real
/// sign-in yet: replace the body of [logIn] with the API call when it exists.
abstract final class AuthSession {
  /// Marks the user as logged in and opens home with nothing to go back to.
  static Future<void> logIn(BuildContext context) async {
    await CacheHelper.setIsLoggedIn(true);
    if (!context.mounted) return;
    context.pushNamedAndClearStack(AppRoutes.home);
  }

  /// Marks the user as logged out and opens login with nothing to go back to.
  static Future<void> logOut(BuildContext context) async {
    await CacheHelper.setIsLoggedIn(false);
    if (!context.mounted) return;
    context.pushNamedAndClearStack(AppRoutes.login);
  }
}

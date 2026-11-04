import 'package:flutter/material.dart';

import '../../features/auth/data/models/auth_options.dart';
import '../../features/auth/data/models/otp_session.dart';
import '../../features/auth/ui/screens/forgot_password_screen.dart';
import '../../features/auth/ui/screens/login_screen.dart';
import '../../features/auth/ui/screens/new_password_screen.dart';
import '../../features/auth/ui/screens/otp_screen.dart';
import '../../features/auth/ui/screens/signup_screen.dart';
import '../../features/home/ui/screens/home_screen.dart';
import '../../features/onboarding/ui/screens/onboarding_screen.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../cache/cache_helper.dart';
import '../di/injection.dart';
import 'app_routes.dart';
import 'slide_page_route.dart';

abstract final class AppRouter {
  /// Lets code without a BuildContext (the auth listener) navigate.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// The first screen, from what was saved on earlier launches:
  /// onboarding on the very first launch, home when already logged in,
  /// login otherwise.
  static String get initialRoute {
    if (!CacheHelper.getIsOnboardingSeen()) return AppRoutes.onboarding;
    if (getIt<AuthCubit>().isLoggedIn) return AppRoutes.home;
    return AppRoutes.login;
  }

  /// Opens only [initialRoute]. Flutter's default would also stack '/'
  /// (home) under any other first route.
  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) => [
    onGenerateRoute(RouteSettings(name: initialRoute)),
  ];

  static AuthOptions get _auth => getIt<AuthOptions>();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final WidgetBuilder builder = switch (settings.name) {
      AppRoutes.onboarding => (_) => const OnboardingScreen(),
      AppRoutes.login => (_) => const LoginScreen(),
      // Turned off in the env: the login screen instead.
      AppRoutes.signup => (
        _,
      ) => _auth.signupEnabled ? const SignupScreen() : const LoginScreen(),
      AppRoutes.forgotPassword =>
        (_) => _auth.forgotPasswordEnabled
            ? const ForgotPasswordScreen()
            : const LoginScreen(),
      AppRoutes.otp => (_) => OtpScreen(
        session: settings.arguments! as OtpSession,
      ),
      AppRoutes.newPassword => (_) => NewPasswordScreen(
        resetToken: settings.arguments! as String,
      ),
      _ => (_) => const HomeScreen(),
    };
    return SlidePageRoute(builder: builder, settings: settings);
  }
}

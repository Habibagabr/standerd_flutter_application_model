import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routes/app_routers.dart';
import '../../../../core/routes/app_routes.dart';
import '../../cubit/auth_cubit.dart';
import '../../cubit/auth_state.dart';

/// Moves the app when the session changes, from any screen:
/// logged in → home, logged out → login, each with no way back.
class AuthNavigationListener extends StatelessWidget {
  const AuthNavigationListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current is Authenticated && previous is! Authenticated ||
          current is Unauthenticated && previous is! Unauthenticated,
      listener: (context, state) {
        final String route = state is Authenticated
            ? AppRoutes.home
            : AppRoutes.login;
        AppRouter.navigatorKey.currentState?.pushNamedAndRemoveUntil(
          route,
          (_) => false,
        );
      },
      child: child,
    );
  }
}

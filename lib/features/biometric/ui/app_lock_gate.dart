import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/extensions/app_themes_extension.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../core/routes/app_routers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../cubit/biometric_cubit.dart';
import '../cubit/biometric_state.dart';
import 'lock_screen.dart';

/// Around the whole app (MaterialApp.builder):
///
/// - While the app is in the background its content is covered, so the
///   recent-apps preview does not show it.
/// - Back after the lock time: the [LockScreen] goes on top of the current
///   screen, which stays as it was.
/// - Tells the user about biometric changes and failures.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  final BiometricCubit _cubit = getIt<BiometricCubit>();
  late final AppLifecycleListener _lifecycle;
  Route<void>? _lockRoute;
  bool _covered = false;

  NavigatorState? get _navigator => AppRouter.navigatorKey.currentState;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: _cover,
      onHide: _cubit.appHidden,
      onShow: _cubit.appShown,
      onResume: _uncover,
    );
    // A cold start of a protected session is locked from the start.
    if (_cubit.state.isLocked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _lock());
    }
  }

  bool get _protects => _cubit.state.isEnabled && getIt<AuthCubit>().isLoggedIn;

  /// On the way out (inactive): the last frame drawn before the app is
  /// hidden, which the recent-apps preview shows. Once hidden, Flutter
  /// draws nothing more.
  void _cover() {
    if (_protects && !_covered) setState(() => _covered = true);
  }

  void _uncover() {
    // The lock screen (if any) is pushed on show; the cover goes after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _covered) setState(() => _covered = false);
    });
  }

  void _lock() {
    final NavigatorState? navigator = _navigator;
    if (navigator == null || _lockRoute?.isActive == true) return;
    // Keyboards and fields underneath stop listening.
    FocusManager.instance.primaryFocus?.unfocus();
    navigator.push(_lockRoute = LockScreen.route());
  }

  void _unlock() {
    final Route<void>? route = _lockRoute;
    _lockRoute = null;
    if (route != null && route.isActive) _navigator?.removeRoute(route);
  }

  /// After the frame: a logout's move to the login screen comes first, so
  /// it does not close the message.
  void _onNotice(BuildContext context, BiometricState state) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _tell(state));

  void _tell(BiometricState state) {
    final BuildContext? screen = AppRouter.navigatorKey.currentContext;
    if (screen == null || !screen.mounted) return;
    switch (state.notice) {
      case BiometricNotice.changed:
        showAppDialog(
          context: screen,
          icon: Icons.fingerprint_rounded,
          title: screen.tr.biometricChangedTitle,
          body: Text(screen.tr.biometricChangedBody),
          showCancel: false,
          barrierDismissible: false,
        );
      case BiometricNotice.revoked:
        screen.showWarningSnackBar(screen.tr.biometricRevoked);
      case BiometricNotice.notEnrolled:
        screen.showWarningSnackBar(screen.tr.biometricNotEnrolled);
      case BiometricNotice.failed:
        screen.showErrorSnackBar(state.message ?? screen.tr.biometricFailed);
      case BiometricNotice.none:
        break;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<BiometricCubit, BiometricState>(
          bloc: _cubit,
          listenWhen: (a, b) => a.isLocked != b.isLocked,
          listener: (_, state) => state.isLocked ? _lock() : _unlock(),
        ),
        BlocListener<BiometricCubit, BiometricState>(
          bloc: _cubit,
          listenWhen: (a, b) => a.noticeCount != b.noticeCount,
          listener: _onNotice,
        ),
      ],
      child: Stack(
        children: [
          widget.child,
          if (_covered) const Positioned.fill(child: _PrivacyCover()),
        ],
      ),
    );
  }
}

/// Hides the app's content in the recent-apps preview.
class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return ColoredBox(
      color: colors.background,
      child: Center(
        child: Icon(
          Icons.lock_rounded,
          size: AppSizes.iconLg * 2,
          color: colors.buttonColor,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/extensions/app_themes_extension.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../core/theme/theme.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/ui/widgets/auth_loading_button.dart';
import '../cubit/biometric_cubit.dart';
import '../cubit/biometric_state.dart';
import 'biometric_prompt_texts.dart';

/// Covers the app while it is locked. It is a route on top of the user's
/// screens, so what was open stays as it was underneath; the back button
/// cannot get past it.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  static Route<void> route() => PageRouteBuilder<void>(
    settings: const RouteSettings(name: '/locked'),
    // At once: nothing of the app may show first.
    transitionDuration: Duration.zero,
    reverseTransitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (_, _, _) => const LockScreen(),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  BiometricCubit get _cubit => getIt<BiometricCubit>();

  @override
  void initState() {
    super.initState();
    // Ask straight away; the button is there if the user cancels.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cubit.unlock(context.biometricPrompt);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final String? name = getIt<AuthCubit>().user?.name;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: screenPadding(),
            child: BlocBuilder<BiometricCubit, BiometricState>(
              bloc: _cubit,
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Icon(
                    Icons.lock_rounded,
                    size: AppSizes.iconLg * 2,
                    color: colors.buttonColor,
                  ),
                  AppGaps.verticalLg,
                  Text(
                    context.tr.appLocked,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineMedium(
                      color: colors.textOnBackground,
                    ),
                  ),
                  if (name != null) ...[
                    AppGaps.verticalXs,
                    Text(
                      context.tr.helloUser(name),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyLarge(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                  AppGaps.verticalSm,
                  Text(
                    context.tr.appLockedBody,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium(
                      color: colors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  AuthLoadingButton(
                    label: context.tr.unlock,
                    loading: state.isBusy,
                    onPressed: () => _cubit.unlock(context.biometricPrompt),
                  ),
                  AppGaps.verticalSm,
                  TextButton(
                    onPressed: state.isBusy ? null : _cubit.usePassword,
                    child: Text(context.tr.usePasswordInstead),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

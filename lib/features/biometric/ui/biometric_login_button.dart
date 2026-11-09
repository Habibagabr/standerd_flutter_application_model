import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../core/theme/theme.dart';
import '../cubit/biometric_cubit.dart';
import '../cubit/biometric_state.dart';
import 'biometric_prompt_texts.dart';

/// "Log in with biometrics" on the login screen, when the user turned it
/// on before (and the env allows it). Nothing otherwise.
class BiometricLoginButton extends StatelessWidget {
  const BiometricLoginButton({super.key});

  @override
  Widget build(BuildContext context) {
    final BiometricCubit cubit = getIt<BiometricCubit>();
    return BlocBuilder<BiometricCubit, BiometricState>(
      bloc: cubit,
      builder: (context, state) {
        if (!state.canLogin) return const SizedBox.shrink();
        return Padding(
          padding: padding(top: AppSpacing.sm),
          child: SizedBox(
            height: AppSizes.buttonHeight,
            child: OutlinedButton.icon(
              onPressed: state.isBusy
                  ? null
                  : () => cubit.loginWithBiometrics(context.biometricPrompt),
              icon: const Icon(Icons.fingerprint_rounded),
              label: Text(context.tr.biometricLogin),
            ),
          ),
        );
      },
    );
  }
}

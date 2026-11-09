import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../core/widgets/widgets.dart';
import '../cubit/biometric_cubit.dart';
import '../cubit/biometric_state.dart';
import 'biometric_prompt_texts.dart';

/// The switch that turns biometric login and the app lock on or off (for
/// a settings screen). Hidden when the env or the phone does not allow it.
class BiometricSettingTile extends StatelessWidget {
  const BiometricSettingTile({super.key});

  @override
  Widget build(BuildContext context) {
    final BiometricCubit cubit = getIt<BiometricCubit>();
    return BlocBuilder<BiometricCubit, BiometricState>(
      bloc: cubit,
      builder: (context, state) {
        if (!state.isSupported) return const SizedBox.shrink();
        return Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.fingerprint_rounded),
            title: Text(context.tr.biometricSettingTitle),
            subtitle: Text(context.tr.biometricSettingBody),
            value: state.isEnabled,
            onChanged: state.isBusy
                ? null
                : (on) async {
                    if (!on) return cubit.disable();
                    final bool done = await cubit.enable(
                      context.biometricPrompt,
                    );
                    if (done && context.mounted) {
                      context.showSuccessSnackBar(context.tr.biometricTurnedOn);
                    }
                  },
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/auth_cubit.dart';
import '../../cubit/auth_state.dart';

/// The login / signup button: a spinner while the request runs, and an
/// error snack bar when it fails.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (_, current) => current is AuthFailure,
      listener: (context, state) => context.showErrorSnackBar(
        (state as AuthFailure).message ?? context.tr.serverErrorMessage,
      ),
      builder: (context, state) {
        final bool loading = state is AuthLoading;
        return SizedBox(
          height: AppSizes.buttonHeight,
          child: ElevatedButton(
            onPressed: loading ? null : onPressed,
            child: loading
                ? SizedBox.square(
                    dimension: AppSizes.iconMd - 4,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: context.appColors.textOnButton,
                    ),
                  )
                : Text(label),
          ),
        );
      },
    );
  }
}

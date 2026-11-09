import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/auth_cubit.dart';
import '../../cubit/auth_state.dart';
import 'auth_loading_button.dart';

/// The login button: a spinner while the request runs, and an error snack
/// bar when it fails.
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
      builder: (context, state) => AuthLoadingButton(
        label: label,
        loading: state is AuthLoading,
        onPressed: onPressed,
      ),
    );
  }
}

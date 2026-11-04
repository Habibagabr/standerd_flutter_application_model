import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/auth_action_cubit.dart';
import '../../cubit/auth_action_state.dart';
import '../../data/repository/auth_repository.dart';
import '../widgets/auth_loading_button.dart';

/// The last step of "forgot password": a new password, allowed by the
/// [resetToken] of the verified code. Then back to login.
class NewPasswordScreen extends StatelessWidget {
  const NewPasswordScreen({super.key, required this.resetToken});

  final String resetToken;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthActionCubit<void>(),
      child: BlocListener<AuthActionCubit<void>, AuthActionState<void>>(
        listener: (context, state) {
          switch (state) {
            case ActionSuccess():
              context.showSuccessSnackBar(context.tr.passwordChanged);
              context.pushNamedAndClearStack(AppRoutes.login);
            case ActionFailure(:final message):
              context.showErrorSnackBar(message);
            default:
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(context.tr.newPasswordTitle)),
          body: _NewPasswordForm(resetToken: resetToken),
        ),
      ),
    );
  }
}

class _NewPasswordForm extends StatefulWidget {
  const _NewPasswordForm({required this.resetToken});

  final String resetToken;

  @override
  State<_NewPasswordForm> createState() => _NewPasswordFormState();
}

class _NewPasswordFormState extends State<_NewPasswordForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthActionCubit<void>>().run(
      (cancelToken) => getIt<AuthRepository>().resetPassword(
        resetToken: widget.resetToken,
        newPassword: _password.text,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: screenPadding(),
          children: [
            Text(
              context.tr.newPasswordBody,
              style: AppTextStyles.bodyLarge(
                color: context.appColors.textSecondary,
              ),
            ),
            AppGaps.verticalLg,
            AppTextField(
              controller: _password,
              label: context.tr.newPassword,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: AppValidators.password(context),
            ),
            AppGaps.verticalMd,
            AppTextField(
              controller: _confirm,
              label: context.tr.confirmPassword,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              validator: AppValidators.matches(context, () => _password.text),
              onSubmitted: (_) => _save(),
            ),
            AppGaps.verticalLg,
            BlocBuilder<AuthActionCubit<void>, AuthActionState<void>>(
              builder: (context, state) => AuthLoadingButton(
                label: context.tr.savePassword,
                loading: state is ActionLoading,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

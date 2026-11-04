import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../core/di/injection.dart';
import '../../cubit/auth_cubit.dart';
import '../../data/models/auth_options.dart';
import '../../../biometric/ui/biometric_login_button.dart';
import '../widgets/auth_submit_button.dart';

/// Log in with an email or a phone number; links to "forgot password" and
/// "create account".
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().login(
      identifier: _identifier.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Sign up and "forgot password" only when the env has them.
    final AuthOptions options = getIt<AuthOptions>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr.login)),
      body: AutofillGroup(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: screenPadding(),
            children: [
              AppTextField(
                controller: _identifier,
                label: context.tr.emailOrPhone,
                prefixIcon: Icons.person_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.email,
                  AutofillHints.telephoneNumber,
                ],
                validator: AppValidators.emailOrPhone(context),
              ),
              AppGaps.verticalMd,
              AppTextField(
                controller: _password,
                label: context.tr.password,
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: AppValidators.password(context),
                onSubmitted: (_) => _submit(),
              ),
              if (options.forgotPasswordEnabled)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () =>
                        context.pushNamed(AppRoutes.forgotPassword),
                    child: Text(context.tr.forgotPassword),
                  ),
                ),
              AppGaps.verticalSm,
              AuthSubmitButton(label: context.tr.login, onPressed: _submit),
              // Only when the user turned it on (and the env allows it).
              const BiometricLoginButton(),
              if (options.signupEnabled) ...[
                AppGaps.verticalSm,
                TextButton(
                  onPressed: () => context.pushNamed(AppRoutes.signup),
                  child: Text(context.tr.noAccountSignup),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

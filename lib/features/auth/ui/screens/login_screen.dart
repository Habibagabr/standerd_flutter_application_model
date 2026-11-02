import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/auth_cubit.dart';
import '../widgets/auth_submit_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr.login)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: screenPadding(),
          children: [
            AppTextField(
              controller: _email,
              label: context.tr.email,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: AppValidators.email(context),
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
            AppGaps.verticalLg,
            AuthSubmitButton(label: context.tr.login, onPressed: _submit),
            TextButton(
              onPressed: () => context.pushReplacementNamed(AppRoutes.signup),
              child: Text(context.tr.noAccountSignup),
            ),
          ],
        ),
      ),
    );
  }
}

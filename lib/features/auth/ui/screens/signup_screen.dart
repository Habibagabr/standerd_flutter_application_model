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

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().signup(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr.signup)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: screenPadding(),
          children: [
            AppTextField(
              controller: _name,
              label: context.tr.name,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: AppValidators.required(context),
            ),
            AppGaps.verticalMd,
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
              autofillHints: const [AutofillHints.newPassword],
              validator: AppValidators.password(context),
              onSubmitted: (_) => _submit(),
            ),
            AppGaps.verticalLg,
            AuthSubmitButton(label: context.tr.signup, onPressed: _submit),
            TextButton(
              onPressed: () => context.pushReplacementNamed(AppRoutes.login),
              child: Text(context.tr.haveAccountLogin),
            ),
          ],
        ),
      ),
    );
  }
}

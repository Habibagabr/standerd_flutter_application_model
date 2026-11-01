import 'package:flutter/material.dart';

import '../../data/auth_session.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr.signup)),
      body: ListView(
        padding: screenPadding(),
        children: [
          AppTextField(
            label: context.tr.name,
            prefixIcon: Icons.person_outline,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
          ),
          AppGaps.verticalMd,
          AppTextField(
            label: context.tr.email,
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
          ),
          AppGaps.verticalMd,
          AppTextField(
            label: context.tr.password,
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
          ),
          AppGaps.verticalLg,
          ElevatedButton(
            onPressed: () => AuthSession.logIn(context),
            child: Text(context.tr.signup),
          ),
          TextButton(
            onPressed: () => context.pushReplacementNamed(AppRoutes.login),
            child: Text(context.tr.haveAccountLogin),
          ),
        ],
      ),
    );
  }
}

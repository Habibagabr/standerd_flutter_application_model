import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../../biometric/ui/biometric_login_button.dart';
import '../../cubit/auth_cubit.dart';
import '../../data/models/auth_options.dart';
import '../widgets/auth_submit_button.dart';

/// Log in with an email or a phone number. The field app is login only:
/// accounts are created by the administration, so "create account" shows
/// only if an env turns `signupEnabled` on (off in every env).
///
/// Same behavior as the template's login (form, autofill, AuthCubit,
/// biometrics); only the look follows the field app's design.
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
    final AuthOptions options = getIt<AuthOptions>();
    final AppThemeColors colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.tileColor,
      body: AutofillGroup(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const _LoginHeader(),
              Padding(
                padding: padding(all: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionCard(
                      title: context.tr.login,
                      gap: AppSpacing.md,
                      children: [
                        Text(
                          context.tr.loginWelcome,
                          style: AppTextStyles.bodyMedium(
                            color: colors.textSecondary,
                          ),
                        ),
                        LabeledField(
                          label: context.tr.emailOrPhone,
                          isRequired: true,
                          child: AppTextField(
                            controller: _identifier,
                            prefixIcon: Icons.person_outline,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.email,
                              AutofillHints.telephoneNumber,
                            ],
                            validator: AppValidators.emailOrPhone(context),
                          ),
                        ),
                        LabeledField(
                          label: context.tr.password,
                          isRequired: true,
                          child: AppTextField(
                            controller: _password,
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            validator: AppValidators.password(context),
                            onSubmitted: (_) => _submit(),
                          ),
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
                        // Keeps the template's logic: spinner while
                        // AuthCubit works, error snack bar on failure.
                        AuthSubmitButton(
                          label: context.tr.login,
                          onPressed: _submit,
                        ),
                        // Shows only when the user turned biometrics on.
                        const BiometricLoginButton(),
                      ],
                    ),
                    AppGaps.verticalMd,
                    // Login only: tell users where accounts come from
                    // instead of a "create account" link.
                    if (options.signupEnabled)
                      TextButton(
                        onPressed: () => context.pushNamed(AppRoutes.signup),
                        child: Text(context.tr.noAccountSignup),
                      )
                    else
                      NoticeBanner(
                        icon: Icons.info_outline_rounded,
                        message: context.tr.loginAccountsNote,
                      ),
                    AppGaps.verticalLg,
                    Text(
                      '© HTS Group',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The red top of the login: HTS logo, app name and system name. Only this
/// screen has it, so it stays private here instead of in the UI kit.
class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final double statusBar = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        statusBar + AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: context.appColors.appBarColor,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Column(
        children: [
          // The header's logo, scaled up for the login.
          Transform.scale(scale: 1.6, child: const HtsLogoBox()),
          AppGaps.verticalLg,
          Text(
            context.tr.appName,
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineMedium(color: AppPalette.white),
          ),
          AppGaps.verticalXs,
          Text(
            context.tr.appSubtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(
              color: AppPalette.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

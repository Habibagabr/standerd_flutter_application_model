import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../cubit/auth_action_cubit.dart';
import '../../cubit/auth_action_state.dart';
import '../../data/models/auth_contact.dart';
import '../../cubit/auth_cubit.dart';
import '../../data/models/auth_options.dart';
import '../../data/models/signup_result.dart';
import '../../data/repository/auth_repository.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/phone_number_field.dart';

/// Create an account with a phone number or an email (two tabs). The code
/// sent to it is checked on the OTP screen, which then logs the user in.
///
/// From the env: with `signupVerification: none` the account is created
/// and logged in at once; with `otp`, only the tabs a code can reach are
/// shown (e.g. no phone tab when `otpChannels` is only "email").
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  void _onResult(BuildContext context, SignupResult result) => switch (result) {
    // The auth listener then opens home.
    SignupComplete(:final user) => getIt<AuthCubit>().loggedIn(user),
    SignupNeedsOtp(:final session) => context.pushNamed(
      AppRoutes.otp,
      arguments: session,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final AuthOptions options = getIt<AuthOptions>();
    final List<(Tab, Widget)> tabs = [
      if (options.signupByPhone)
        (
          Tab(
            icon: const Icon(Icons.phone_iphone_rounded),
            text: context.tr.phone,
          ),
          const _SignupForm(withPhone: true),
        ),
      if (options.signupByEmail)
        (
          Tab(icon: const Icon(Icons.email_outlined), text: context.tr.email),
          const _SignupForm(withPhone: false),
        ),
    ];

    return BlocProvider(
      create: (_) => AuthActionCubit<SignupResult>(),
      child:
          BlocListener<
            AuthActionCubit<SignupResult>,
            AuthActionState<SignupResult>
          >(
            listener: (context, state) => switch (state) {
              ActionSuccess(:final data) => _onResult(context, data),
              ActionFailure(:final message) => context.showErrorSnackBar(
                message,
              ),
              _ => null,
            },
            child: DefaultTabController(
              length: tabs.length,
              child: Scaffold(
                appBar: AppBar(
                  title: Text(context.tr.createAccount),
                  // One way only: no tabs.
                  bottom: tabs.length > 1
                      ? TabBar(tabs: [for (final (tab, _) in tabs) tab])
                      : null,
                ),
                body: tabs.length > 1
                    ? TabBarView(children: [for (final (_, form) in tabs) form])
                    : tabs.single.$2,
              ),
            ),
          ),
    );
  }
}

/// The same form in both tabs: name, the phone or the email, password.
class _SignupForm extends StatefulWidget {
  const _SignupForm({required this.withPhone});

  final bool withPhone;

  @override
  State<_SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<_SignupForm>
    with AutomaticKeepAliveClientMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final PhoneNumberController _phone = PhoneNumberController();
  final TextEditingController _password = TextEditingController();

  // What was typed survives switching tabs.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final AuthContact contact = widget.withPhone
        ? _phone.contact
        : AuthContact.parse(_email.text);
    context.read<AuthActionCubit<SignupResult>>().run(
      (cancelToken) => getIt<AuthRepository>().signup(
        name: _name.text.trim(),
        contact: contact,
        password: _password.text,
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AutofillGroup(
      child: Form(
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
            if (widget.withPhone)
              PhoneNumberField(controller: _phone)
            else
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
            BlocBuilder<
              AuthActionCubit<SignupResult>,
              AuthActionState<SignupResult>
            >(
              builder: (context, state) => AuthLoadingButton(
                label: context.tr.createAccount,
                loading: state is ActionLoading,
                onPressed: _submit,
              ),
            ),
            AppGaps.verticalSm,
            TextButton(
              onPressed: () => context.canPop
                  ? context.pop()
                  : context.pushReplacementNamed(AppRoutes.login),
              child: Text(context.tr.haveAccountLogin),
            ),
          ],
        ),
      ),
    );
  }
}

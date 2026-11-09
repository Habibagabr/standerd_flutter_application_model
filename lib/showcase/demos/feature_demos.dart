import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/routes/app_routes.dart';
import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_cubit.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/auth_contact.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/auth_options.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/otp_channel.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/otp_session.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/user_data.dart';
import 'package:standerd_flutter_application_model/features/auth/data/repository/auth_repository.dart';
import 'package:standerd_flutter_application_model/features/auth/ui/widgets/role_gate.dart';
import 'package:standerd_flutter_application_model/features/biometric/cubit/biometric_cubit.dart';
import 'package:standerd_flutter_application_model/features/biometric/cubit/biometric_state.dart';
import 'package:standerd_flutter_application_model/features/biometric/ui/biometric_setting_tile.dart';
import 'package:standerd_flutter_application_model/features/home/ui/screens/home_screen.dart';

import '../demo_kit.dart';

// ── 28. Authentication ──

class AuthenticationDemo extends StatelessWidget {
  const AuthenticationDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final UserData? user = context.currentUser;
    return Column(
      children: [
        DemoSection(
          title: 'Session',
          note:
              'Demo login: an email starting with "admin" logs in as an admin.',
          child: Column(
            children: [
              CheckRow('Logged in', ok: user != null),
              InfoRow('Name', user?.name),
              InfoRow('Email', user?.email),
              InfoRow('Role', user?.role.name),
            ],
          ),
        ),
        DemoSection(
          title: 'Role-based UI (RoleGate)',
          note: 'Each line is visible only to its role.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final UserRole role in [
                UserRole.admin,
                UserRole.manager,
                UserRole.user,
              ])
                RoleGate(
                  roles: {role},
                  fallback: CheckRow(
                    '${role.name} content',
                    ok: false,
                    detail: 'hidden',
                  ),
                  child: CheckRow(
                    '${role.name} content',
                    ok: true,
                    detail: 'visible',
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Logout',
          child: OutlinedButton.icon(
            onPressed: () => context.read<AuthCubit>().logout(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log out'),
          ),
        ),
      ],
    );
  }
}

// ── 29. OTP ──

class OtpDemo extends StatelessWidget {
  const OtpDemo({super.key});

  static const AuthContact _phone = PhoneContact(
    dialCode: '+20',
    number: '1012345689',
  );
  static const AuthContact _email = EmailContact('habiba@hts.com');

  @override
  Widget build(BuildContext context) {
    final List<OtpChannel> channels = getIt<AuthOptions>().channels;
    final EnvConfig env = getIt<EnvConfig>();
    return Column(
      children: [
        DemoSection(
          title: 'OTP configuration (${env.environment.name})',
          note: 'From config/${env.environment.name}.json.',
          child: Column(
            children: [
              InfoRow(
                'Channels (otpChannels)',
                env.auth.otpChannels.join(', '),
              ),
              InfoRow('Sign-up check', env.auth.signupVerification.name),
              InfoRow('Forgot password by', env.auth.forgotPasswordMethod.name),
              InfoRow('SMS autofill', env.auth.smsAutofill.name),
              const InfoRow('Demo code', AuthRepository.demoOtp),
            ],
          ),
        ),
        _codeScreens(context, channels),
      ],
    );
  }

  Widget _codeScreens(BuildContext context, List<OtpChannel> channels) {
    return DemoSection(
      title: 'Open the code screen',
      note:
          'One button per channel above. Enter the demo code '
          '${AuthRepository.demoOtp}: a wrong code shows an error; resend '
          'has a countdown; SMS can autofill on Android.',
      child: channels.isEmpty
          ? const Text('No OTP channel is turned on in this env.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final OtpChannel channel in channels)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pushNamed(
                        AppRoutes.otp,
                        arguments: OtpSession(
                          id: 'showcase-${channel.id}',
                          purpose: OtpPurpose.resetPassword,
                          contact: channel.reaches == ContactKind.phone
                              ? _phone
                              : _email,
                          channel: channel,
                        ),
                      ),
                      child: Text('Code by ${channel.id}'),
                    ),
                  ),
              ],
            ),
    );
  }
}

// ── 30. Auth screens ──

class AuthScreensDemo extends StatelessWidget {
  const AuthScreensDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthOptions auth = getIt<AuthOptions>();
    void open(String route, [Object? arguments]) =>
        Navigator.of(context).pushNamed(route, arguments: arguments);
    return Column(
      children: [
        DemoSection(
          title: 'What this env shows',
          child: Column(
            children: [
              CheckRow('Sign-up link and screen', ok: auth.signupEnabled),
              CheckRow('Sign-up needs a code', ok: auth.signupNeedsOtp),
              CheckRow('Sign-up by phone tab', ok: auth.signupByPhone),
              CheckRow('Sign-up by email tab', ok: auth.signupByEmail),
              CheckRow('Forgot password', ok: auth.forgotPasswordEnabled),
              CheckRow('Reset by code (else by link)', ok: auth.resetByOtp),
            ],
          ),
        ),
        DemoSection(
          title: 'Open a screen',
          note: 'Screens turned off in the env open login instead.',
          child: DemoButtons(
            children: [
              OutlinedButton(
                onPressed: () => open(AppRoutes.login),
                child: const Text('Login'),
              ),
              OutlinedButton(
                onPressed: () => open(AppRoutes.signup),
                child: const Text('Sign-up'),
              ),
              OutlinedButton(
                onPressed: () => open(AppRoutes.forgotPassword),
                child: const Text('Forgot password'),
              ),
              OutlinedButton(
                onPressed: () =>
                    open(AppRoutes.newPassword, 'showcase-reset-token'),
                child: const Text('New password'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── 31. Biometrics and app lock ──

class BiometricDemo extends StatelessWidget {
  const BiometricDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final BiometricCubit cubit = getIt<BiometricCubit>();
    final EnvConfig env = getIt<EnvConfig>();
    return Column(
      children: [
        DemoSection(
          title: 'Biometric configuration (${env.environment.name})',
          note: 'From config/${env.environment.name}.json.',
          child: Column(
            children: [
              CheckRow(
                'Biometrics on (biometricEnabled)',
                ok: env.biometric.enabled,
              ),
              InfoRow(
                'Lock after (appLockAfterSeconds)',
                '${env.biometric.lockAfter.inSeconds} s',
              ),
            ],
          ),
        ),
        const DemoSection(
          title: 'Turn it on',
          note:
              'Then leave the app (home button) for longer than the lock '
              'time and come back: the content is covered and a fingerprint '
              'or face opens it on the same screen. Log out and the login '
              'screen offers biometric login.',
          child: BiometricSettingTile(),
        ),
        DemoSection(
          title: 'State',
          child: BlocBuilder<BiometricCubit, BiometricState>(
            bloc: cubit,
            builder: (context, state) => Column(
              children: [
                CheckRow('Supported (env + phone)', ok: state.isSupported),
                CheckRow('Enabled by the user', ok: state.isEnabled),
                CheckRow('Locked now', ok: state.isLocked),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── 32. Onboarding ──

class OnboardingDemo extends StatelessWidget {
  const OnboardingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Intro pages',
      note: 'Shown only on the very first launch; open them again here.',
      child: FilledButton(
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.onboarding),
        child: const Text('Open onboarding'),
      ),
    );
  }
}

// ── 33. Template home ──

class TemplateHomeDemo extends StatelessWidget {
  const TemplateHomeDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'The real home screen',
      note:
          'This module list replaces it for now. Remove lib/showcase/ (see '
          'its README) and this is the home every project starts '
          'from.',
      child: FilledButton(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const HomeScreen())),
        child: const Text('Open the template home'),
      ),
    );
  }
}

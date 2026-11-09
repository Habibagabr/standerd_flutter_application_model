import 'package:app_permissions/app_permissions.dart';
import 'package:app_upload/app_upload.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:standerd_flutter_application_model/core/cache/cache_helper.dart';
import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/core/cubits/connectivity_cubit/connectivity_cubit.dart';
import 'package:standerd_flutter_application_model/core/cubits/main_app_cubit/main_app_cubit.dart';
import 'package:standerd_flutter_application_model/core/cubits/main_app_cubit/main_app_state.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/error/reporting/error_reporter.dart';
import 'package:standerd_flutter_application_model/core/extensions/extensions.dart';
import 'package:standerd_flutter_application_model/core/firebase/app_firebase_service.dart';
import 'package:standerd_flutter_application_model/core/network/network.dart';
import 'package:standerd_flutter_application_model/core/routes/app_routes.dart';
import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/core/utils/utils.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';
import 'package:standerd_flutter_application_model/core/widgets/app_segmented_tile_btn.dart';
import 'package:standerd_flutter_application_model/core/widgets/app_switch.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_cubit.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/auth_options.dart';
import 'package:standerd_flutter_application_model/features/auth/data/repository/auth_repository.dart';
import 'package:standerd_flutter_application_model/features/biometric/cubit/biometric_cubit.dart';
import 'package:standerd_flutter_application_model/l10n/app_localizations.dart';

import '../demo_kit.dart';

// ── 1. Environment configuration ──

class EnvConfigDemo extends StatelessWidget {
  const EnvConfigDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final EnvConfig env = getIt<EnvConfig>();
    final auth = env.auth;
    return Column(
      children: [
        DemoSection(
          title: 'App',
          child: Column(
            children: [
              InfoRow('Environment', env.environment.name),
              InfoRow('API base URL', env.baseUrl),
              InfoRow('Token strategy', env.tokenStrategy.name),
            ],
          ),
        ),
        DemoSection(
          title: 'Firebase',
          child: Column(
            children: [
              CheckRow('Firebase', ok: env.firebase.enabled),
              CheckRow(
                'Push notifications',
                ok: env.firebase.pushNotificationsEnabled,
              ),
              CheckRow(
                'Crash reporting',
                ok: env.firebase.crashReportingEnabled,
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Authentication',
          child: Column(
            children: [
              CheckRow('Sign-up', ok: auth.signupEnabled),
              InfoRow('Sign-up check', auth.signupVerification.name),
              CheckRow('Forgot password', ok: auth.forgotPasswordEnabled),
              InfoRow('Reset by', auth.forgotPasswordMethod.name),
              InfoRow('OTP channels', auth.otpChannels.join(', ')),
              InfoRow('SMS autofill', auth.smsAutofill.name),
            ],
          ),
        ),
        DemoSection(
          title: 'Security',
          child: Column(
            children: [
              CheckRow('Biometric login', ok: env.biometric.enabled),
              InfoRow(
                'App lock after',
                '${env.biometric.lockAfter.inSeconds} s',
              ),
              CheckRow('SSL pinning (config)', ok: env.ssl.pinningEnabled),
              CheckRow('SSL pinning active', ok: env.usesSslPinning),
              InfoRow('Pins', env.ssl.pins.length),
            ],
          ),
        ),
      ],
    );
  }
}

// ── 2. Dependency injection ──

class DependencyInjectionDemo extends StatelessWidget {
  const DependencyInjectionDemo({super.key});

  static final Map<String, bool Function()> _services = {
    'EnvConfig': getIt.isRegistered<EnvConfig>,
    'AppErrorReporter': getIt.isRegistered<AppErrorReporter>,
    'AppFirebaseService': getIt.isRegistered<AppFirebaseService>,
    'TokenStorage': getIt.isRegistered<TokenStorage>,
    'TokenManager': getIt.isRegistered<TokenManager>,
    'Dio': getIt.isRegistered<Dio>,
    'ApiClient': getIt.isRegistered<ApiClient>,
    'AuthOptions': getIt.isRegistered<AuthOptions>,
    'AuthRepository': getIt.isRegistered<AuthRepository>,
    'MainAppCubit': getIt.isRegistered<MainAppCubit>,
    'AuthCubit': getIt.isRegistered<AuthCubit>,
    'BiometricCubit': getIt.isRegistered<BiometricCubit>,
    'ConnectivityCubit': getIt.isRegistered<ConnectivityCubit>,
    'PermissionService': getIt.isRegistered<PermissionService>,
    'UploadController': getIt.isRegistered<UploadController>,
  };

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Registered in get_it',
      note: 'Each line asks get_it whether the service is registered.',
      child: Column(
        children: [
          for (final MapEntry<String, bool Function()> s in _services.entries)
            CheckRow(s.key, ok: s.value()),
        ],
      ),
    );
  }
}

// ── 9. Firebase ──

class FirebaseDemo extends StatelessWidget {
  const FirebaseDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AppFirebaseService firebase = getIt<AppFirebaseService>();
    final config = firebase.config;
    return DemoSection(
      title: 'Services',
      note: config.enabled
          ? 'Started at launch; each module is optional.'
          : 'firebaseEnabled is false in this env: Firebase is skipped '
                'entirely and errors go to the console reporter.',
      child: Column(
        children: [
          CheckRow('Firebase enabled in env', ok: config.enabled),
          CheckRow('Firebase ready', ok: firebase.isReady),
          CheckRow(
            'Push notifications',
            ok: firebase.startedModules.contains('pushNotifications'),
            detail: config.pushNotificationsEnabled
                ? 'on in env'
                : 'off in env',
          ),
          CheckRow(
            'Crash reporting',
            ok: firebase.startedModules.contains('crashReporting'),
            detail: config.crashReportingEnabled ? 'on in env' : 'off in env',
          ),
        ],
      ),
    );
  }
}

// ── 10. Connectivity ──

class ConnectivityDemo extends StatefulWidget {
  const ConnectivityDemo({super.key});

  @override
  State<ConnectivityDemo> createState() => _ConnectivityDemoState();
}

class _ConnectivityDemoState extends State<ConnectivityDemo> {
  String? _result;
  bool? _ok;

  Future<void> _check() async {
    setState(() => _result = 'Checking…');
    final bool online = await context.read<ConnectivityCubit>().check();
    if (!mounted) return;
    setState(() {
      _ok = online;
      _result = online
          ? 'Online: a real server answered over HTTPS.'
          : 'Offline: no server answered.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Internet status',
      note:
          'Turn Wi-Fi and data off: the bar appears on top of every '
          'screen. Turn them on: it goes away by itself.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlocBuilder<ConnectivityCubit, InternetStatus>(
            builder: (context, status) => CheckRow(
              'Live status',
              ok: status == InternetStatus.connected,
              detail: status.name,
            ),
          ),
          AppGaps.verticalSm,
          OutlinedButton(onPressed: _check, child: const Text('Check now')),
          ResultBox(_result, ok: _ok),
        ],
      ),
    );
  }
}

// ── 11. Local cache ──

class CacheDemo extends StatefulWidget {
  const CacheDemo({super.key});

  @override
  State<CacheDemo> createState() => _CacheDemoState();
}

class _CacheDemoState extends State<CacheDemo> {
  @override
  Widget build(BuildContext context) {
    final String? user = CacheHelper.getUserData();
    return DemoSection(
      title: 'Saved values',
      note: 'Change the language or theme, then refresh.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoRow('Language', CacheHelper.getLanguageCode()),
          InfoRow('Dark mode', CacheHelper.getIsDarkMode()),
          InfoRow('Onboarding seen', CacheHelper.getIsOnboardingSeen()),
          InfoRow('Biometric login on', CacheHelper.getBiometricEnabled()),
          InfoRow(
            'Saved user',
            user == null ? null : '${user.length} chars of JSON',
          ),
          InfoRow(
            'Saved contacts',
            CacheHelper.getLastContacts() == null ? 'none' : 'yes',
          ),
          AppGaps.verticalSm,
          OutlinedButton(
            onPressed: () => setState(() {}),
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }
}

// ── 12. Language and theme ──

class SettingsDemo extends StatelessWidget {
  const SettingsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final MainAppCubit cubit = context.read<MainAppCubit>();
    return DemoSection(
      title: 'Live switch',
      note:
          'The whole app changes at once, including right-to-left for '
          'Arabic, and the choice is saved.',
      child: BlocBuilder<MainAppCubit, MainAppState>(
        builder: (context, state) => Column(
          children: [
            AppSwitch(
              title: 'Dark mode',
              value: state.isDarkMode,
              onChanged: cubit.setDarkMode,
            ),
            AppSegmentedTileBtn(
              title: const Text('Language'),
              value: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'ar', label: Text('العربية')),
              ],
              onChanged: cubit.changeLanguage,
              selected: state.languageCode,
            ),
          ],
        ),
      ),
    );
  }
}

// ── 14. Routing ──

class RoutingDemo extends StatelessWidget {
  const RoutingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthOptions auth = getIt<AuthOptions>();
    return DemoSection(
      title: 'Open a route',
      note: 'Routes turned off in the env open the login screen instead.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (String name, String route, bool on) in [
            ('Onboarding', AppRoutes.onboarding, true),
            ('Login', AppRoutes.login, true),
            ('Sign-up', AppRoutes.signup, auth.signupEnabled),
            (
              'Forgot password',
              AppRoutes.forgotPassword,
              auth.forgotPasswordEnabled,
            ),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(name),
              subtitle: Text(on ? route : '$route (off in env → login)'),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: () => Navigator.of(context).pushNamed(route),
            ),
        ],
      ),
    );
  }
}

// ── 15. Localization ──

class LocalizationDemo extends StatelessWidget {
  const LocalizationDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
    final List<(String, String Function(AppLocalizations))> samples = [
      ('login', (t) => t.login),
      ('logout', (t) => t.logout),
      ('forgot password', (t) => t.forgotPassword),
      ('1 hour ago', (t) => t.hoursAgo(1)),
      ('2 hours ago', (t) => t.hoursAgo(2)),
      ('5 minutes ago', (t) => t.minutesAgo(5)),
      ('yesterday', (t) => t.yesterday),
    ];
    return DemoSection(
      title: 'English and Arabic',
      note:
          'Generated from lib/l10n/*.arb; Arabic plurals have their own '
          'forms (one, two, few, many).',
      child: Table(
        columnWidths: const {0: FlexColumnWidth(), 1: FlexColumnWidth()},
        children: [
          for (final (_, String Function(AppLocalizations) text) in samples)
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(text(en)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(text(ar), textDirection: TextDirection.rtl),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ── 16. Utilities ──

class UtilitiesDemo extends StatefulWidget {
  const UtilitiesDemo({super.key});

  @override
  State<UtilitiesDemo> createState() => _UtilitiesDemoState();
}

class _UtilitiesDemoState extends State<UtilitiesDemo> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final Debouncer _debouncer = Debouncer();
  final Throttler _throttler = Throttler(interval: const Duration(seconds: 2));
  int _keystrokes = 0;
  int _searches = 0;
  int _taps = 0;
  int _accepted = 0;

  @override
  void dispose() {
    _debouncer.dispose();
    _throttler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DemoSection(
          title: 'Validators',
          note: 'Type, then press Validate: messages are translated.',
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Email',
                  prefixIcon: Icons.email_outlined,
                  validator: AppValidators.email(context),
                ),
                AppGaps.verticalSm,
                AppTextField(
                  label: 'Password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: AppValidators.password(context),
                ),
                AppGaps.verticalSm,
                OutlinedButton(
                  onPressed: () => _form.currentState!.validate(),
                  child: const Text('Validate'),
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          title: 'Masking',
          note: 'How a saved contact is shown on forgot password.',
          child: Column(
            children: [
              InfoRow('habiba@hts.com', Masking.email('habiba@hts.com')),
              InfoRow(
                '+20 1012345689',
                Masking.phone('1012345689', dialCode: '+20'),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Debouncer',
          note: 'Type fast: the search runs once you stop for 0.5 s.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                hint: 'Search…',
                prefixIcon: Icons.search_rounded,
                onChanged: (_) {
                  setState(() => _keystrokes++);
                  _debouncer.run(() {
                    if (mounted) setState(() => _searches++);
                  });
                },
              ),
              InfoRow('Keystrokes', _keystrokes),
              InfoRow('Searches sent', _searches),
            ],
          ),
        ),
        DemoSection(
          title: 'Throttler',
          note: 'Tap many times: only one tap every 2 s is accepted.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                onPressed: () {
                  setState(() => _taps++);
                  _throttler.run(() => setState(() => _accepted++));
                },
                child: const Text('Tap me fast'),
              ),
              InfoRow('Taps', _taps),
              InfoRow('Accepted', _accepted),
            ],
          ),
        ),
      ],
    );
  }
}

// ── 17. Date and number formatting ──

class FormattingDemo extends StatelessWidget {
  const FormattingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final List<(String, DateTime)> orders = [
      ('Order #1042', now.subtract(const Duration(minutes: 3))),
      ('Order #1041', now.subtract(const Duration(hours: 1, minutes: 5))),
      ('Order #1040', now.subtract(const Duration(days: 1, hours: 2))),
      ('Order #1039', now.subtract(const Duration(days: 4))),
      ('Order #1012', now.subtract(const Duration(days: 40))),
      ('Order #0950', now.subtract(const Duration(days: 420))),
    ];
    return Column(
      children: [
        DemoSection(
          title: 'Order dates in a list',
          note: 'listLabel (left) and timeAgo (right), in the app language.',
          child: Column(
            children: [
              for (final (String name, DateTime date) in orders)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(name),
                  subtitle: Text(date.listLabel(context)),
                  trailing: Text(date.timeAgo(context)),
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Dates',
          child: Column(
            children: [
              InfoRow('dateText', now.dateText(context)),
              InfoRow('longDateText', now.longDateText(context)),
              InfoRow('timeText', now.timeText(context)),
              InfoRow('startOfDay', now.startOfDay),
              InfoRow('toServerString (UTC)', now.toServerString()),
            ],
          ),
        ),
        DemoSection(
          title: 'Numbers',
          child: Column(
            children: [
              InfoRow('1234.5.toMoney', 1234.5.toMoney(context)),
              InfoRow('in EGP', 1234.5.toMoney(context, currency: 'EGP')),
              InfoRow('1200 followers', '${1200.toCompact(context)} followers'),
              InfoRow('3400000.toCompact', 3400000.toCompact(context)),
              InfoRow('1234567.toDecimal', 1234567.toDecimal(context)),
              InfoRow('0.25.toPercent', 0.25.toPercent(context)),
            ],
          ),
        ),
      ],
    );
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/cache/cache_helper.dart';
import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/auth_contact.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/auth_options.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/otp_channel.dart';
import 'package:standerd_flutter_application_model/features/auth/ui/widgets/otp_code_field.dart';

import '../../helpers/launch_app.dart';

AuthConfig config({
  bool signupEnabled = true,
  String signupVerification = 'otp',
  bool forgotPasswordEnabled = true,
  String forgotPasswordMethod = 'otp',
  String otpChannels = 'sms,whatsapp,email',
  String smsAutofill = 'userConsent',
}) => AuthConfig.fromValues(
  signupEnabled: signupEnabled,
  signupVerification: signupVerification,
  forgotPasswordEnabled: forgotPasswordEnabled,
  forgotPasswordMethod: forgotPasswordMethod,
  otpChannels: otpChannels,
  smsAutofill: smsAutofill,
);

void main() {
  group('Reading the env', () {
    test('every config file has valid auth settings', () {
      for (final env in AppEnvironment.values) {
        final Map<String, dynamic> json = jsonDecode(
          File('config/${env.name}.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        for (final key in [
          'signupEnabled',
          'signupVerification',
          'forgotPasswordEnabled',
          'forgotPasswordMethod',
          'otpChannels',
          'otpSmsAutofill',
        ]) {
          expect(json, contains(key), reason: '${env.name}.json: $key');
        }
        expect(AuthOptions(AuthConfig.fromJson(json)).channels, isNotEmpty);
      }
    });

    test('a wrong value fails and names the key', () {
      for (final (key, build) in [
        ('signupVerification', () => config(signupVerification: 'email')),
        ('forgotPasswordMethod', () => config(forgotPasswordMethod: 'sms')),
        ('otpSmsAutofill', () => config(smsAutofill: 'auto')),
      ]) {
        expect(
          build,
          throwsA(isA<ArgumentError>().having((e) => e.name, 'key', key)),
        );
      }
    });

    test('codes without any channel fail at launch', () {
      expect(
        () => config(otpChannels: ''),
        throwsA(
          isA<ArgumentError>().having((e) => e.name, 'key', 'otpChannels'),
        ),
      );
      // No flow sends codes: no channel needed.
      expect(
        config(
          signupVerification: 'none',
          forgotPasswordMethod: 'link',
          otpChannels: '',
        ).usesOtp,
        isFalse,
      );
    });

    test('an unknown channel fails and lists the known ones', () {
      expect(
        () => AuthOptions(config(otpChannels: 'sms,pigeon')),
        throwsA(
          isA<ArgumentError>()
              .having((e) => e.name, 'key', 'otpChannels')
              .having((e) => e.message, 'message', contains('whatsapp')),
        ),
      );
    });

    test('the env order decides the default channel', () {
      final AuthOptions options = AuthOptions(
        config(otpChannels: 'whatsapp, sms'),
      );
      expect(options.channelsFor(AuthContact.parse('01012345689')), [
        const WhatsAppOtp(),
        const SmsOtp(),
      ]);
      expect(options.channelsFor(const EmailContact('a@b.com')), isEmpty);
    });
  });

  group('Screens follow the env', () {
    Finder field(String label) =>
        find.widgetWithText(TextFormField, label).hitTestable();

    const Map<String, Object> onboarded = {CacheKeys.isOnboardingSeen: true};

    testWidgets('login only: no sign up, no forgot password', (tester) async {
      await launchWith(
        tester,
        saved: onboarded,
        auth: config(signupEnabled: false, forgotPasswordEnabled: false),
      );
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      expect(find.text("Don't have an account? Sign up"), findsNothing);
      expect(find.text('Forgot password?'), findsNothing);
    });

    testWidgets('sign up without a check logs in at once', (tester) async {
      await launchWith(
        tester,
        saved: onboarded,
        auth: config(signupVerification: 'none'),
      );
      await tester.tap(find.text("Don't have an account? Sign up"));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(Tab, 'Email'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Name'), 'Habiba');
      await tester.enterText(field('Email'), 'habiba@hts.com');
      await tester.enterText(field('Password'), 'secret123');
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Create account').hitTestable(),
      );
      await tester.pumpAndSettle();
      expect(find.text('Enter the code'), findsNothing);
      expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
      expect(find.text('Hello, Habiba'), findsOneWidget);
    });

    testWidgets('codes by email only: sign up has no phone tab', (
      tester,
    ) async {
      await launchWith(
        tester,
        saved: onboarded,
        auth: config(otpChannels: 'email'),
      );
      await tester.tap(find.text("Don't have an account? Sign up"));
      await tester.pumpAndSettle();
      expect(find.byType(TabBar), findsNothing);
      expect(field('Email'), findsOneWidget);
      expect(field('Phone number'), findsNothing);
    });

    testWidgets('the first channel of the env is used', (tester) async {
      await launchWith(
        tester,
        saved: onboarded,
        auth: config(otpChannels: 'whatsapp,sms'),
      );
      await tester.tap(find.text("Don't have an account? Sign up"));
      await tester.pumpAndSettle();
      await tester.enterText(field('Name'), 'Habiba');
      await tester.enterText(field('Phone number'), '01012345689');
      await tester.enterText(field('Password'), 'secret123');
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Create account').hitTestable(),
      );
      await pumpFor(tester);
      expect(
        find.text('We sent a 6-digit code by WhatsApp to'),
        findsOneWidget,
      );
      expect(find.text('Send by SMS instead'), findsOneWidget);
      expect(find.text('Send by Email instead'), findsNothing);
    });

    testWidgets('SMS autofill off: the code is typed', (tester) async {
      await launchWith(
        tester,
        saved: onboarded,
        auth: config(smsAutofill: 'off'),
      );
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Email or phone number'), '01012345689');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send code'));
      await pumpFor(tester);
      expect(find.text('We sent a 6-digit code by SMS to'), findsOneWidget);
      expect(
        tester.widget<OtpCodeField>(find.byType(OtpCodeField)).readSms,
        isFalse,
      );
    });

    testWidgets('forgot password by link: says where the link went', (
      tester,
    ) async {
      await launchWith(
        tester,
        saved: onboarded,
        auth: config(forgotPasswordMethod: 'link'),
      );
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Email or phone number'), 'habiba@hts.com');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send link'));
      await tester.pumpAndSettle();

      expect(find.text('Check your messages'), findsOneWidget);
      expect(find.text('h••••a@hts.com'), findsOneWidget);
      expect(find.text('Enter the code'), findsNothing);

      await tester.tap(find.text('Back to login'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
    });

    testWidgets('codes by email only: a phone is refused, saved phones '
        'are not offered', (tester) async {
      await launchWith(
        tester,
        saved: {
          ...onboarded,
          CacheKeys.lastContacts:
              '[{"type":"phone","dialCode":"+20","number":"1012345689"},'
              '{"type":"email","value":"habiba@hts.com"}]',
        },
        auth: config(otpChannels: 'email'),
      );
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('h••••a@hts.com'), findsOneWidget);
      expect(find.text('+20 ••••••••89'), findsNothing);

      await tester.tap(find.text('Use another email or phone number'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Email or phone number'), '01012345689');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send code'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Codes are sent by email only'),
        findsOneWidget,
      );
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';

import 'package:standerd_flutter_application_model/core/cache/cache_helper.dart';
import 'package:standerd_flutter_application_model/core/config/auth_config.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/utils/masking.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_cubit.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/auth_contact.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/auth_options.dart';
import 'package:standerd_flutter_application_model/features/auth/data/models/otp_channel.dart';

import '../../helpers/launch_app.dart';

void main() {
  group('Masking', () {
    test('email keeps the first and last letter and the domain', () {
      expect(Masking.email('habiba@hts.com'), 'h••••a@hts.com');
      expect(Masking.email('ab@x.com'), 'a••••@x.com');
    });

    test('phone keeps the country code and the last two digits', () {
      expect(Masking.phone('1012345689', dialCode: '+20'), '+20 ••••••••89');
    });
  });

  group('AuthContact.parse', () {
    test('an @ means email (lower case)', () {
      expect(
        AuthContact.parse(' User@HTS.com '),
        const EmailContact('user@hts.com'),
      );
    });

    test('phone numbers, with or without the country code', () {
      const PhoneContact expected = PhoneContact(
        dialCode: '+20',
        number: '1012345689',
      );
      expect(AuthContact.parse('01012345689'), expected);
      expect(AuthContact.parse('+20 101 234 5689'), expected);
      expect(AuthContact.parse('00201012345689'), expected);
      expect(
        AuthContact.parse('+966512345678'),
        const PhoneContact(dialCode: '+966', number: '512345678'),
      );
    });

    test('saved and read back the same', () {
      for (final contact in [
        const EmailContact('a@b.com'),
        const PhoneContact(dialCode: '+20', number: '1012345689'),
      ]) {
        expect(AuthContact.fromJson(contact.toJson()), contact);
      }
    });
  });

  test('channels: SMS then WhatsApp for phones, email for emails', () {
    final AuthOptions options = AuthOptions(AuthConfig.defaults);
    expect(options.channelsFor(AuthContact.parse('01012345689')), [
      const SmsOtp(),
      const WhatsAppOtp(),
    ]);
    expect(options.channelsFor(const EmailContact('a@b.com')), [
      const EmailOtp(),
    ]);
    expect(const SmsOtp().isSms, isTrue);
    expect(const EmailOtp().isSms, isFalse);
  });

  group('Screens', () {
    Finder field(String label) =>
        find.widgetWithText(TextFormField, label).hitTestable();

    Future<void> enterCode(WidgetTester tester, String code) async {
      await tester.enterText(find.byType(Pinput), code);
      await pumpFor(tester);
    }

    Future<void> openPhoneSignup(WidgetTester tester) async {
      await launch(tester, {CacheKeys.isOnboardingSeen: true});
      await tester.tap(find.text("Don't have an account? Sign up"));
      await tester.pumpAndSettle();
      await tester.enterText(field('Name'), 'Habiba');
      await tester.enterText(field('Phone number'), '010 1234 5689');
      await tester.enterText(field('Password'), 'secret123');
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Create account').hitTestable(),
      );
      await pumpFor(tester);
    }

    testWidgets('sign up opens on the phone tab; the email tab switches', (
      tester,
    ) async {
      await launch(tester, {CacheKeys.isOnboardingSeen: true});
      await tester.tap(find.text("Don't have an account? Sign up"));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Create account'), findsOneWidget);
      expect(field('Phone number'), findsOneWidget);
      expect(field('Email'), findsNothing);

      await tester.tap(find.widgetWithText(Tab, 'Email'));
      await tester.pumpAndSettle();
      expect(field('Email'), findsOneWidget);
      expect(field('Phone number'), findsNothing);
    });

    testWidgets('phone sign up: SMS code to the masked number', (tester) async {
      await openPhoneSignup(tester);
      expect(find.text('We sent a 6-digit code by SMS to'), findsOneWidget);
      expect(find.text('+20 ••••••••89'), findsOneWidget);
      expect(find.text('Send by WhatsApp instead'), findsOneWidget);
      expect(find.text('Resend code in 01:00'), findsOneWidget);
    });

    testWidgets('a wrong code says so and stays', (tester) async {
      await openPhoneSignup(tester);
      await enterCode(tester, '000000');
      expect(find.textContaining('The code is wrong'), findsOneWidget);
      expect(getIt<AuthCubit>().isLoggedIn, isFalse);

      // Typing again hides the error.
      await tester.enterText(find.byType(Pinput), '1');
      await pumpFor(tester);
      expect(find.textContaining('The code is wrong'), findsNothing);
    });

    testWidgets('the right code logs in and opens home', (tester) async {
      await openPhoneSignup(tester);
      await enterCode(tester, '123456');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
      expect(getIt<AuthCubit>().user!.phone, '+201012345689');
    });

    testWidgets('resend waits for the countdown, then starts it again', (
      tester,
    ) async {
      await openPhoneSignup(tester);
      expect(find.text('Resend code'), findsNothing);

      await tester.pump(const Duration(seconds: 59));
      expect(find.text('Resend code in 00:01'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await pumpFor(tester);
      expect(find.text('Resend code'), findsOneWidget);

      await tester.tap(find.text('Resend code'));
      await pumpFor(tester);
      expect(find.text('A new code was sent.'), findsOneWidget);
      expect(find.text('Resend code in 01:00'), findsOneWidget);
      // Let the snack bar go.
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('"Send by WhatsApp instead" switches the channel', (
      tester,
    ) async {
      await openPhoneSignup(tester);
      await tester.tap(find.text('Send by WhatsApp instead'));
      await pumpFor(tester);
      expect(
        find.text('We sent a 6-digit code by WhatsApp to'),
        findsOneWidget,
      );
      expect(find.text('Send by SMS instead'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('forgot password offers the last login, masked; '
        'the code leads to a new password, then login', (tester) async {
      // Logged in with an email before, then logged out.
      await launch(tester, {CacheKeys.isOnboardingSeen: true});
      await tester.enterText(field('Email or phone number'), 'habiba@hts.com');
      await tester.enterText(field('Password'), 'secret123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();
      await getIt<AuthCubit>().logout();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('We will send a code to:'), findsOneWidget);
      expect(find.text('h••••a@hts.com'), findsOneWidget);
      expect(find.text('habiba@hts.com'), findsNothing);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Send code'));
      await pumpFor(tester);
      expect(find.text('We sent a 6-digit code by email to'), findsOneWidget);
      expect(find.text('h••••a@hts.com'), findsOneWidget);

      await enterCode(tester, '123456');
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(AppBar, 'Choose a new password'),
        findsOneWidget,
      );

      await tester.enterText(field('New password'), 'newpass1');
      await tester.enterText(field('Confirm password'), 'newpass2');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save password'));
      await tester.pumpAndSettle();
      expect(find.text('The passwords do not match.'), findsOneWidget);

      await tester.enterText(field('Confirm password'), 'newpass1');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save password'));
      await pumpFor(tester);
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(find.textContaining('Your password was changed'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });

    testWidgets('forgot password with nothing saved: type an email or phone', (
      tester,
    ) async {
      await launch(tester, {CacheKeys.isOnboardingSeen: true});
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('We will send a code to:'), findsNothing);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Send code'));
      await tester.pumpAndSettle();
      expect(find.text('This field is required.'), findsOneWidget);

      await tester.enterText(field('Email or phone number'), '01012345689');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send code'));
      await pumpFor(tester);
      expect(find.text('We sent a 6-digit code by SMS to'), findsOneWidget);
      expect(find.text('+20 ••••••••89'), findsOneWidget);
    });

    testWidgets('"Use another" switches from the saved contact to typing', (
      tester,
    ) async {
      await launch(tester, {
        CacheKeys.isOnboardingSeen: true,
        CacheKeys.lastContacts:
            '[{"type":"phone","dialCode":"+20","number":"1012345689"},'
            '{"type":"email","value":"habiba@hts.com"}]',
      });
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      // The phone they logged in with first, then their email.
      expect(find.text('+20 ••••••••89'), findsOneWidget);
      expect(find.text('h••••a@hts.com'), findsOneWidget);

      await tester.tap(find.text('Use another email or phone number'));
      await tester.pumpAndSettle();
      expect(field('Email or phone number'), findsOneWidget);
      expect(find.text('+20 ••••••••89'), findsNothing);
    });
  });
}

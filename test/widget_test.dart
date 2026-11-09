import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';

import 'package:standerd_flutter_application_model/core/cache/cache_helper.dart';
import 'package:standerd_flutter_application_model/core/widgets/app_switch.dart';

import 'helpers/launch_app.dart';
import 'helpers/test_users.dart';

void main() {
  testWidgets('First launch shows onboarding, Get started opens login', (
    tester,
  ) async {
    await launch(tester);
    expect(find.text('Welcome'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Stay organized'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
    expect(CacheHelper.getIsOnboardingSeen(), true);
  });

  testWidgets('Skip on onboarding opens login', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
  });

  testWidgets('Onboarding seen before: starts on login, login opens home', (
    tester,
  ) async {
    await launch(tester, {CacheKeys.isOnboardingSeen: true});
    expect(find.text('Welcome'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email or phone number'),
      'user@hts.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(CacheHelper.getUserData(), isNotNull);
  });

  testWidgets('Login with empty or bad fields shows errors and stays', (
    tester,
  ) async {
    await launch(tester, {CacheKeys.isOnboardingSeen: true});

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsNWidgets(2));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email or phone number'),
      'not-an-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123',
    );
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email or phone number.'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
    expect(CacheHelper.getUserData(), isNull);
  });

  testWidgets('Sign up by email: the emailed code opens home', (tester) async {
    await launch(tester, {CacheKeys.isOnboardingSeen: true});
    await tester.tap(find.text("Don't have an account? Sign up"));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Email'));
    await tester.pumpAndSettle();

    Finder field(String label) =>
        find.widgetWithText(TextFormField, label).hitTestable();
    await tester.enterText(field('Name'), 'Habiba');
    await tester.enterText(field('Email'), 'user@hts.com');
    await tester.enterText(field('Password'), 'secret123');
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Create account').hitTestable(),
    );
    // The code screen never settles (cursor, countdown): pump a while.
    await pumpFor(tester);

    expect(find.text('We sent a 6-digit code by email to'), findsOneWidget);
    expect(find.text('u••••r@hts.com'), findsOneWidget);
    expect(CacheHelper.getUserData(), isNull, reason: 'not before the code');

    await tester.enterText(find.byType(Pinput), '123456');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
    expect(find.text('Hello, Habiba'), findsOneWidget);
    expect(CacheHelper.getUserData(), isNotNull);
  });

  testWidgets('Already logged in: starts on home, logout opens login', (
    tester,
  ) async {
    await launch(tester, {
      CacheKeys.isOnboardingSeen: true,
      CacheKeys.userData: savedUser,
    });
    expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    // Jump the page to its end: dragging its middle would scroll the demo
    // list inside it instead.
    final ScrollableState page = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    page.position.jumpTo(page.position.maxScrollExtent);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
    expect(CacheHelper.getUserData(), isNull);
  });

  testWidgets('Main cubit switches language and theme', (tester) async {
    await launch(tester, {
      CacheKeys.isOnboardingSeen: true,
      CacheKeys.userData: savedUser,
    });

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'الرئيسية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(AppBar))),
      TextDirection.rtl,
    );
    expect(CacheHelper.getLanguageCode(), 'ar');

    await tester.tap(
      find.descendant(
        of: find.byType(AppSwitch),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(AppBar))).brightness,
      Brightness.dark,
    );
    expect(CacheHelper.getIsDarkMode(), true);
  });

  testWidgets('A normal user sees their name and role, not the admin card', (
    tester,
  ) async {
    await launch(tester, {
      CacheKeys.isOnboardingSeen: true,
      CacheKeys.userData: savedUser,
    });
    expect(find.text('Hello, Habiba'), findsOneWidget);
    expect(find.text('Role: user'), findsOneWidget);
    expect(find.text('Admin panel'), findsNothing);
  });

  testWidgets('An admin sees the admin card', (tester) async {
    await launch(tester, {
      CacheKeys.isOnboardingSeen: true,
      CacheKeys.userData: savedAdmin,
    });
    expect(find.text('Role: admin'), findsOneWidget);
    expect(find.text('Admin panel'), findsOneWidget);
  });

  testWidgets('After login, a restart opens home as the same user', (
    tester,
  ) async {
    await launch(tester, {CacheKeys.isOnboardingSeen: true});
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email or phone number'),
      'admin@hts.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('Admin panel'), findsOneWidget);

    // Restart with what login saved on disk.
    final String saved = CacheHelper.getUserData()!;
    await tester.pumpWidget(const SizedBox());
    await launch(tester, {
      CacheKeys.isOnboardingSeen: true,
      CacheKeys.userData: saved,
    });
    expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
    expect(find.text('Hello, admin'), findsOneWidget);
    expect(find.text('Admin panel'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:standerd_flutter_application_model/core/cache/cache_helper.dart';
import 'package:standerd_flutter_application_model/main.dart';

/// Starts the app with [saved] already on disk, as if from earlier launches.
Future<void> launch(
  WidgetTester tester, [
  Map<String, Object> saved = const {},
]) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(saved);
  await CacheHelper.init();
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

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

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
    expect(CacheHelper.getIsLoggedIn(), true);
  });

  testWidgets('Already logged in: starts on home, logout opens login', (
    tester,
  ) async {
    await launch(tester, {
      CacheKeys.isOnboardingSeen: true,
      CacheKeys.isLoggedIn: true,
    });
    expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Logout'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
    expect(CacheHelper.getIsLoggedIn(), false);
  });

  testWidgets('Main cubit switches language and theme', (tester) async {
    await launch(tester, {
      CacheKeys.isOnboardingSeen: true,
      CacheKeys.isLoggedIn: true,
    });

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'الرئيسية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(AppBar))),
      TextDirection.rtl,
    );
    expect(CacheHelper.getLanguageCode(), 'ar');

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(AppBar))).brightness,
      Brightness.dark,
    );
    expect(CacheHelper.getIsDarkMode(), true);
  });
}

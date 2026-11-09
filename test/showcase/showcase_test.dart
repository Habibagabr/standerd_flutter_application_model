// Tests of lib/showcase/. Delete this folder together with it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:standerd_flutter_application_model/core/cache/cache_helper.dart';
import 'package:standerd_flutter_application_model/core/routes/app_routers.dart';
import 'package:standerd_flutter_application_model/features/home/ui/screens/home_screen.dart';
import 'package:standerd_flutter_application_model/showcase/demo_kit.dart';
import 'package:standerd_flutter_application_model/showcase/demo_server.dart';
import 'package:standerd_flutter_application_model/showcase/showcase.dart';
import 'package:standerd_flutter_application_model/showcase/showcase_home.dart';
import 'package:standerd_flutter_application_model/showcase/showcase_modules.dart';

import '../helpers/launch_app.dart';
import '../helpers/test_users.dart';

/// Modules whose features need a real device or the network to build.
const Set<int> _needsDevice = {22};

const Map<String, Object> _loggedIn = {
  CacheKeys.isOnboardingSeen: true,
  CacheKeys.userData: '',
};

Future<void> launchShowcase(WidgetTester tester) async {
  // What main() does in the app.
  installShowcase();
  await launch(tester, {..._loggedIn, CacheKeys.userData: savedUser});
}

/// Filters the home to [number] and opens its bar.
Future<void> openBar(WidgetTester tester, int number) async {
  final ShowcaseModule m = showcaseModules.firstWhere(
    (m) => m.number == number,
  );
  await tester.enterText(find.byType(TextField).first, '$number');
  await pumpFor(tester);
  await tester.tap(find.text('${m.number}. ${m.name}'));
  await pumpFor(tester);
}

void main() {
  tearDown(AppRouter.screenOverrides.clear);

  test('33 modules, numbered 1 to 33 like the Excel sheet', () {
    expect(showcaseModules.map((m) => m.number), [
      for (var i = 1; i <= 33; i++) i,
    ]);
  });

  testWidgets('the home is the showcase, with one bar per module', (
    tester,
  ) async {
    await launchShowcase(tester);
    expect(find.byType(ShowcaseHome), findsOneWidget);
    expect(find.text('33 modules done'), findsOneWidget);
    expect(find.byType(ModuleBar), findsWidgets);
  });

  testWidgets('a closed bar builds nothing; tapping it shows its features', (
    tester,
  ) async {
    await launchShowcase(tester);
    await tester.enterText(find.byType(TextField).first, '17');
    await pumpFor(tester);
    expect(find.text('Order dates in a list'), findsNothing);
    await tester.tap(find.text('17. Date and number formatting'));
    await pumpFor(tester);
    expect(find.text('Order dates in a list'), findsOneWidget);
    expect(find.text('Numbers'), findsOneWidget);
  });

  testWidgets('every module bar opens without an error', (tester) async {
    await launchShowcase(tester);
    for (final ShowcaseModule m in showcaseModules) {
      if (_needsDevice.contains(m.number)) continue;
      await openBar(tester, m.number);
      expect(tester.takeException(), isNull, reason: 'module ${m.number}');
      expect(
        find.descendant(
          of: find.byType(ModuleBar),
          matching: find.byType(DemoSection),
        ),
        findsWidgets,
        reason: 'module ${m.number} shows its features',
      );
    }
  });

  testWidgets('safe API: a 404 is a failure, 200 a success', (tester) async {
    await launchShowcase(tester);
    await openBar(tester, 3);
    await tester.tap(find.text('404'));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.textContaining('ApiFailure (notFound)'), findsOneWidget);
    await tester.tap(find.text('200 OK'));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.textContaining('ApiSuccess: Running shoes'), findsOneWidget);
  });

  testWidgets('leaving the slow screen cancels its request', (tester) async {
    await launchShowcase(tester);
    await openBar(tester, 4);
    await tester.tap(find.text('Open a slow screen'));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.text('Slow screen'), findsOneWidget);

    AppRouter.navigatorKey.currentState!.pop();
    await pumpFor(tester);
    expect(DemoServer.instance.log.value.first, contains('CANCELLED /slow'));
    // Lets the server's 8 s timer end before the test does.
    await pumpFor(tester, const Duration(seconds: 9));
  });

  testWidgets('without installShowcase the normal home opens', (tester) async {
    await launch(tester, {..._loggedIn, CacheKeys.userData: savedUser});
    expect(find.byType(ShowcaseHome), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/cache/cache_helper.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/routes/app_routers.dart';
import 'package:standerd_flutter_application_model/features/auth/cubit/auth_cubit.dart';
import 'package:standerd_flutter_application_model/features/biometric/data/biometric_vault.dart';

import '../../helpers/launch_app.dart';
import '../../helpers/test_users.dart';

/// The phone's biometric storage, in memory. A new fingerprint is
/// [biometricsChanged]: the system drops the key, so the secret is gone.
class FakeVault implements BiometricVault {
  BiometricAvailability available = BiometricAvailability.available;
  String? secret;

  /// Results for the next reads, before the normal behaviour.
  final List<VaultRead> nextReads = [];
  bool cancelSave = false;
  int prompts = 0;

  void biometricsChanged() => secret = null;

  @override
  Future<BiometricAvailability> availability() async => available;

  @override
  Future<void> save(String value, BiometricPromptTexts texts) async {
    prompts++;
    if (cancelSave) throw Exception('cancelled');
    secret = value;
  }

  @override
  Future<VaultRead> read(
    BiometricPromptTexts texts, {
    required bool expectsSecret,
  }) async {
    prompts++;
    if (nextReads.isNotEmpty) return nextReads.removeAt(0);
    final String? value = secret;
    if (value != null) return VaultUnlocked(value);
    return expectsSecret
        ? const VaultBiometricsChanged()
        : const VaultFailed('empty');
  }

  @override
  Future<void> clear() async => secret = null;
}

/// The token the demo API gives [testUser].
final String testUserToken = 'demo-biometric:$savedUser';

void main() {
  late FakeVault vault;
  late DateTime now;

  setUp(() {
    vault = FakeVault();
    now = DateTime(2026, 11, 5, 9);
  });

  const Map<String, Object> loggedInWithBiometrics = {
    CacheKeys.isOnboardingSeen: true,
    CacheKeys.biometricEnabled: true,
  };

  Future<void> start(
    WidgetTester tester, {
    bool loggedIn = true,
    bool enabled = true,
  }) => launch(
    tester,
    {
      CacheKeys.isOnboardingSeen: true,
      CacheKeys.biometricEnabled: enabled,
      if (loggedIn) CacheKeys.userData: savedUser,
    },
    vault,
    () => now,
  );

  /// Puts the app in the background for [away], then brings it back.
  Future<void> leaveApp(WidgetTester tester, Duration away) async {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    now = now.add(away);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  final Finder lockScreen = find.text('The app is locked');

  testWidgets('off in the env: no setting, no lock, no login button', (
    tester,
  ) async {
    // No vault: the env default, biometricEnabled false.
    await launch(tester, {
      ...loggedInWithBiometrics,
      CacheKeys.userData: savedUser,
    });
    expect(lockScreen, findsNothing);
    expect(find.text('Biometric login and app lock'), findsNothing);

    await getIt<AuthCubit>().logout();
    await tester.pumpAndSettle();
    expect(find.text('Log in with biometrics'), findsNothing);
  });

  group('Turning it on', () {
    testWidgets('the switch saves the token behind the fingerprint', (
      tester,
    ) async {
      await start(tester, enabled: false);
      final Finder tile = find.text('Biometric login and app lock');
      expect(tile, findsOneWidget);

      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(vault.secret, testUserToken);
      expect(CacheHelper.getBiometricEnabled(), isTrue);
      expect(find.text('Biometric login is on.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });

    testWidgets('no fingerprint set up: says so, stays off', (tester) async {
      vault.available = BiometricAvailability.notEnrolled;
      await start(tester, enabled: false);
      await tester.tap(find.text('Biometric login and app lock'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Set up a fingerprint'), findsOneWidget);
      expect(CacheHelper.getBiometricEnabled(), isFalse);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });

    testWidgets('cancelling the prompt keeps it off', (tester) async {
      vault.cancelSave = true;
      await start(tester, enabled: false);
      await tester.tap(find.text('Biometric login and app lock'));
      await tester.pumpAndSettle();
      expect(CacheHelper.getBiometricEnabled(), isFalse);
      expect(vault.secret, isNull);
    });
  });

  group('App lock', () {
    testWidgets('a cold start is locked until the fingerprint matches', (
      tester,
    ) async {
      vault
        ..secret = testUserToken
        ..nextReads.add(const VaultCancelled());
      await start(tester);
      expect(lockScreen, findsOneWidget);
      expect(find.text('Hello, Habiba'), findsOneWidget);

      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(lockScreen, findsNothing);
      expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
    });

    testWidgets('back after the lock time: locked over the same screen, '
        'which keeps what was typed', (tester) async {
      vault.secret = testUserToken;
      await start(tester); // unlocks itself at start
      expect(lockScreen, findsNothing);

      // The user is on some screen, typing.
      AppRouter.navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: TextField(key: Key('note'))),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('note')), 'half a message');

      // Away for less than the lock time: nothing.
      await leaveApp(tester, const Duration(seconds: 29));
      expect(lockScreen, findsNothing);

      vault.nextReads.add(const VaultCancelled());
      await leaveApp(tester, const Duration(seconds: 30));
      expect(lockScreen, findsOneWidget);

      // The back button does not get past the lock.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(lockScreen, findsOneWidget);

      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(lockScreen, findsNothing);
      expect(find.text('half a message'), findsOneWidget);
    });

    testWidgets('while away, the content is covered', (tester) async {
      vault.secret = testUserToken;
      await start(tester);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);

      // Leaving: the frame drawn at "inactive" is what the recent-apps
      // preview shows (nothing is drawn once hidden).
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
    });

    testWidgets('"use your password instead" opens login, '
        'biometric login stays on', (tester) async {
      vault
        ..secret = testUserToken
        ..nextReads.add(const VaultCancelled());
      await start(tester);
      await tester.tap(find.text('Log in with your password instead'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      expect(find.text('Log in with biometrics'), findsOneWidget);
    });
  });

  group('Biometric change', () {
    testWidgets('at the lock: turned off, logged out, told why', (
      tester,
    ) async {
      vault.secret = testUserToken;
      vault.nextReads.add(const VaultCancelled());
      await start(tester);
      expect(lockScreen, findsOneWidget);

      // A new fingerprint is added in the phone's settings.
      vault.biometricsChanged();
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();

      expect(find.text('Biometrics changed'), findsOneWidget);
      expect(getIt<AuthCubit>().isLoggedIn, isFalse);
      expect(CacheHelper.getBiometricEnabled(), isFalse);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
      expect(find.text('Log in with biometrics'), findsNothing);
    });

    testWidgets('at biometric login: turned off, password needed', (
      tester,
    ) async {
      await start(tester, loggedIn: false);
      // On, but the key was dropped by a new fingerprint.
      expect(find.text('Log in with biometrics'), findsOneWidget);
      await tester.tap(find.text('Log in with biometrics'));
      await tester.pumpAndSettle();

      expect(find.text('Biometrics changed'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Log in with biometrics'), findsNothing);
      expect(getIt<AuthCubit>().isLoggedIn, isFalse);
    });
  });

  group('Biometric login', () {
    testWidgets('the fingerprint logs in as the user who turned it on', (
      tester,
    ) async {
      vault.secret = testUserToken;
      await start(tester, loggedIn: false);
      await tester.tap(find.text('Log in with biometrics'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);
      expect(find.text('Hello, Habiba'), findsOneWidget);
      expect(lockScreen, findsNothing, reason: 'just checked: no lock');
    });

    testWidgets('a token the server refused: turned off, says why', (
      tester,
    ) async {
      vault.secret = 'revoked-token';
      await start(tester, loggedIn: false);
      await tester.tap(find.text('Log in with biometrics'));
      await tester.pumpAndSettle();
      expect(find.textContaining('no longer valid'), findsOneWidget);
      expect(CacheHelper.getBiometricEnabled(), isFalse);
      expect(vault.secret, isNull);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });
  });
}

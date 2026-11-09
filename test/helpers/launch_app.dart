import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:standerd_flutter_application_model/core/config/env_config.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/features/biometric/cubit/biometric_cubit.dart';
import 'package:standerd_flutter_application_model/features/biometric/data/biometric_vault.dart';
import 'package:standerd_flutter_application_model/main.dart';

import 'fake_capabilities.dart';
import 'fake_connectivity.dart';

/// An SMS that never comes (no SMS on the test machine).
class NoSmsRetriever implements SmsRetriever {
  @override
  bool get listenForMultipleSms => false;

  @override
  Future<String?> getSmsCode() async => null;

  @override
  Future<void> dispose() async {}
}

/// Starts the app with [saved] already on disk, as if from earlier launches.
///
/// With [vault], biometrics are on in the env (lock after [lockAfter]) and
/// the app uses that vault and [clock], started like `main()` does.
Future<void> launch(
  WidgetTester tester, [
  Map<String, Object> saved = const {},
  BiometricVault? vault,
  DateTime Function()? clock,
  Duration lockAfter = const Duration(seconds: 30),
]) => launchWith(
  tester,
  saved: saved,
  vault: vault,
  clock: clock,
  lockAfter: lockAfter,
);

/// [launch] with an [auth] config, as if from `config/<env>.json`.
Future<void> launchWith(
  WidgetTester tester, {
  Map<String, Object> saved = const {},
  AuthConfig auth = AuthConfig.defaults,
  BiometricVault? vault,
  DateTime Function()? clock,
  Duration lockAfter = const Duration(seconds: 30),
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(saved);
  // A fresh getIt per test, built from the saved values above.
  await getIt.reset();
  await setupDependencies(
    env: EnvConfig(
      environment: AppEnvironment.dev,
      baseUrl: 'https://dev-api.example.com',
      tokenStrategy: TokenStrategy.single,
      auth: auth,
    ),
  );
  useFakeConnectivity();
  useFakeCapabilities();
  getIt
    ..unregister<SmsRetriever>()
    ..registerFactory<SmsRetriever>(NoSmsRetriever.new);
  if (vault != null) {
    getIt
      ..unregister<BiometricVault>()
      ..registerSingleton<BiometricVault>(vault)
      ..unregister<BiometricCubit>()
      ..registerSingleton<BiometricCubit>(
        BiometricCubit(
          config: BiometricConfig(enabled: true, lockAfter: lockAfter),
          vault: vault,
          repository: getIt(),
          auth: getIt(),
          clock: clock,
        ),
      );
    await getIt<BiometricCubit>().init();
  }
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

/// Pumps frames for [duration], for screens that never settle (the code
/// screen's cursor and countdown).
Future<void> pumpFor(
  WidgetTester tester, [
  Duration duration = const Duration(milliseconds: 600),
]) async {
  const Duration frame = Duration(milliseconds: 50);
  for (Duration t = Duration.zero; t < duration; t += frame) {
    await tester.pump(frame);
  }
}

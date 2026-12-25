import 'package:app_permissions/app_permissions.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pinput/pinput.dart';

import '../../capabilities/capabilities.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/data/models/auth_options.dart';
import '../../features/auth/data/repository/auth_repository.dart';
import '../../features/auth/data/sms/smart_auth_sms_retriever.dart';
import '../../features/biometric/cubit/biometric_cubit.dart';
import '../../features/biometric/data/biometric_vault.dart';
import '../../features/record_violation/data/repository/codings_repository.dart';
import '../../features/record_violation/data/repository/drafts_repository.dart';
import '../../features/record_violation/data/repository/location_repository.dart';
import '../../features/record_violation/data/sources/codings_local_source.dart';
import '../../features/record_violation/data/sources/codings_remote_source.dart';
import '../../shared/data/repository/registrar_violations_repository.dart';
import '../cache/cache_helper.dart';
import '../config/env_config.dart';
import '../cubits/connectivity_cubit/connectivity_cubit.dart';
import '../cubits/main_app_cubit/main_app_cubit.dart';
import '../error/reporting/error_reporter.dart';
import '../firebase/firebase.dart';
import '../network/network.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies({
  EnvConfig? env,
  AppErrorReporter? errorReporter,
}) async {
  // Created now, not lazily, so a wrong value in the JSON fails at launch.
  getIt.registerSingleton<EnvConfig>(env ?? EnvConfig.fromEnvironment());
  // The same reporter the GlobalErrorHandler uses: report caught errors
  // with getIt<AppErrorReporter>().recordError(error, stack).
  getIt.registerSingleton<AppErrorReporter>(
    errorReporter ?? AppErrorReporter(),
  );

  // Firebase: does nothing unless config/<env>.json turns it on. Add new
  // Firebase services to the list (see FirebaseModule).
  getIt.registerLazySingleton<AppFirebaseService>(
    () => AppFirebaseService(
      config: getIt<EnvConfig>().firebase,
      reporter: getIt<AppErrorReporter>(),
      modules: [
        // First, so it reports the other modules failing.
        CrashReportingModule(appReporter: getIt()),
        PushNotificationsModule(
          // TODO: send the id to the API so it can push to this device,
          // and remove it on onUnregistered.
          onRegistered: (registrationId) async {},
        ),
      ],
    ),
  );

  await CacheHelper.init();

  // Network: the token strategy in config/<env>.json picks the manager.
  getIt.registerLazySingleton<TokenStorage>(TokenStorage.new);
  getIt.registerLazySingleton<TokenManager>(
    () => TokenManager.forStrategy(
      getIt<EnvConfig>().tokenStrategy,
      storage: getIt(),
      refreshDio: DioFactory.createBare(getIt()),
    ),
  );
  getIt.registerLazySingleton<Dio>(
    () => DioFactory.create(
      env: getIt(),
      tokenManager: getIt(),
      // A 401 that cannot be fixed logs the user out and opens login.
      onSessionExpired: () => getIt<AuthCubit>().sessionExpired(),
      languageCode: () => getIt<MainAppCubit>().state.languageCode,
      // A request that cannot reach the server re-checks the internet now.
      onConnectionError: () => getIt<ConnectivityCubit>().check(),
    ),
  );

  // Every API call goes through it: safe (never throws), and each call
  // takes the CancelToken of its screen cubit or CancelScope.app.
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(getIt<Dio>(), reporter: getIt<AppErrorReporter>()),
  );

  // Repositories
  // Reads the code from the SMS on the OTP screen (Android).
  // Which auth screens and OTP channels exist (config/<env>.json). Built
  // now: an unknown channel id fails at launch.
  getIt.registerSingleton<AuthOptions>(AuthOptions(getIt<EnvConfig>().auth));
  getIt.registerFactory<SmsRetriever>(
    () => SmartAuthSmsRetriever(
      mode: getIt<AuthOptions>().config.smsAutofill == SmsAutofill.retriever
          ? SmsAutofillMode.retriever
          : SmsAutofillMode.userConsent,
    ),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(tokenManager: getIt(), options: getIt()),
  );
  getIt.registerLazySingleton<RegistrarViolationsRepository>(
    RegistrarViolationsRepository.new,
  );
  getIt.registerLazySingleton<DraftsRepository>(DraftsRepository.new);
  getIt.registerLazySingleton<LocationRepository>(LocationRepository.new);
  getIt.registerLazySingleton<CodingsRemoteSource>(CodingsRemoteSource.new);
  getIt.registerLazySingleton<CodingsLocalSource>(CodingsLocalSource.new);
  getIt.registerLazySingleton<CodingsRepository>(
    () => CodingsRepository(remote: getIt(), local: getIt()),
  );

  // App-wide cubits
  getIt.registerLazySingleton<MainAppCubit>(MainAppCubit.new);
  getIt.registerLazySingleton<AuthCubit>(() => AuthCubit(getIt()));
  // Biometric login and the app lock: off unless config/<env>.json says
  // biometricEnabled.
  getIt.registerLazySingleton<BiometricVault>(BiometricStorageVault.new);
  getIt.registerLazySingleton<BiometricCubit>(
    () => BiometricCubit(
      config: getIt<EnvConfig>().biometric,
      vault: getIt(),
      repository: getIt(),
      auth: getIt(),
    ),
  );
  // Real internet, not just Wi-Fi on: drives the offline banner.
  getIt.registerLazySingleton<ConnectivityCubit>(
    () => ConnectivityCubit(
      checker: HttpInternetChecker(),
      networkChanges: Connectivity().onConnectivityChanged,
    ),
  );

  // Permissions, and the optional capabilities this app uses (camera,
  // location tracking, uploads): see lib/capabilities/capabilities.dart.
  getIt.registerLazySingleton<PermissionService>(PermissionHandlerService.new);
  registerCapabilities(getIt);
}

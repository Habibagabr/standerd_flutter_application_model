import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/data/repository/auth_repository.dart';
import '../cache/cache_helper.dart';
import '../config/env_config.dart';
import '../cubits/connectivity_cubit/connectivity_cubit.dart';
import '../cubits/main_app_cubit/main_app_cubit.dart';
import '../network/network.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies({EnvConfig? env}) async {
  // Created now, not lazily, so a wrong value in the JSON fails at launch.
  getIt.registerSingleton<EnvConfig>(env ?? EnvConfig.fromEnvironment());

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

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(tokenManager: getIt()),
  );

  // App-wide cubits
  getIt.registerLazySingleton<MainAppCubit>(MainAppCubit.new);
  getIt.registerLazySingleton<AuthCubit>(() => AuthCubit(getIt()));
  // Real internet, not just Wi-Fi on: drives the offline banner.
  getIt.registerLazySingleton<ConnectivityCubit>(
    () => ConnectivityCubit(
      checker: HttpInternetChecker(),
      networkChanges: Connectivity().onConnectivityChanged,
    ),
  );
}

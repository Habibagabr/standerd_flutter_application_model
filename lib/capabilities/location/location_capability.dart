import 'package:app_location/app_location.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../core/config/env_config.dart';
import '../../core/network/network.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/cubit/auth_state.dart';
import 'location_tracking_cubit.dart';

void registerLocationCapability(GetIt getIt) {
  getIt.registerLazySingleton<LocationTracker>(LocationTracker.new);
  getIt.registerLazySingleton<LocationTrackingCubit>(() {
    final LocationTrackingCubit cubit = LocationTrackingCubit(getIt());
    // Logging out stops the tracking.
    getIt<AuthCubit>().stream.listen((state) {
      if (state is Unauthenticated) cubit.stop();
    });
    return cubit;
  });
}

/// The entry point of the tracking service. Android calls it in a new
/// isolate, also after a reboot, so it must stay top-level and cannot use
/// anything set up in main() (getIt, cubits, the cache).
@pragma('vm:entry-point')
void startLocationTrackingTask() {
  FlutterForegroundTask.setTaskHandler(
    LocationTaskHandler(send: _sendLocations),
  );
}

Dio? _dio;

/// Sends a batch to [ApiEndpoints.locations] with the logged-in user's
/// token, read from secure storage like the app does.
Future<void> _sendLocations(List<Map<String, dynamic>> points) async {
  final Dio dio = _dio ??= _createDio();
  await dio.post<Object?>(ApiEndpoints.locations, data: {'locations': points});
}

Dio _createDio() {
  // Compile-time values: the same config/<env>.json as the app.
  final EnvConfig env = EnvConfig.fromEnvironment();
  return DioFactory.create(
    env: env,
    tokenManager: TokenManager.forStrategy(
      env.tokenStrategy,
      storage: TokenStorage(),
      refreshDio: DioFactory.createBare(env),
    ),
    // Logged out, or the session ended: stop tracking this device.
    onSessionExpired: FlutterForegroundTask.stopService,
    languageCode: () => 'en',
  );
}

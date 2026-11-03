import 'dart:async';

import 'package:app_location/app_location.dart';
import 'package:app_permissions/app_permissions.dart';
import 'package:app_upload/app_upload.dart';

import 'package:standerd_flutter_application_model/capabilities/location/location_tracking_cubit.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';

/// The tracking service without Android: starts and stops in memory.
class FakeLocationTracker implements LocationTracker {
  bool running = false;
  bool gpsOn = true;
  bool batteryUnrestricted = true;
  int starts = 0;
  final StreamController<Position> positionsController =
      StreamController<Position>.broadcast();

  @override
  String get channelId => 'test';

  @override
  String get channelName => 'test';

  @override
  Duration get flushInterval => const Duration(seconds: 30);

  @override
  void init() {}

  @override
  Stream<Position> get positions => positionsController.stream;

  @override
  Future<bool> get isRunning async => running;

  @override
  Future<bool> get isLocationServiceEnabled async => gpsOn;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> get isIgnoringBatteryOptimizations async => batteryUnrestricted;

  @override
  Future<bool> requestIgnoreBatteryOptimization() async =>
      batteryUnrestricted = true;

  @override
  Future<void> start({
    required String notificationTitle,
    required String notificationText,
    required void Function() callback,
  }) async {
    starts++;
    running = true;
  }

  @override
  Future<void> stop() async => running = false;
}

/// Permissions answered from [statuses]; [request] gives [onRequest].
class FakePermissionService implements PermissionService {
  FakePermissionService({
    Map<AppPermission, PermissionResult>? statuses,
    this.onRequest = PermissionResult.granted,
  }) : statuses = statuses ?? {};

  final Map<AppPermission, PermissionResult> statuses;
  PermissionResult onRequest;
  final List<AppPermission> requested = [];
  int settingsOpened = 0;

  @override
  Future<PermissionResult> status(AppPermission permission) async =>
      statuses[permission] ?? PermissionResult.denied;

  @override
  Future<PermissionResult> request(AppPermission permission) async {
    requested.add(permission);
    return statuses[permission] = onRequest;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// Swaps the platform-backed capability services in getIt for fakes.
({FakeLocationTracker tracker, FakePermissionService permissions})
useFakeCapabilities({UploadController? uploads}) {
  final tracker = FakeLocationTracker();
  final permissions = FakePermissionService();
  getIt
    ..unregister<LocationTracker>()
    ..registerSingleton<LocationTracker>(tracker)
    ..unregister<LocationTrackingCubit>()
    ..registerLazySingleton<LocationTrackingCubit>(
      () => LocationTrackingCubit(tracker),
    )
    ..unregister<PermissionService>()
    ..registerSingleton<PermissionService>(permissions);
  if (uploads != null) {
    getIt
      ..unregister<UploadController>()
      ..registerSingleton<UploadController>(uploads);
  }
  return (tracker: tracker, permissions: permissions);
}

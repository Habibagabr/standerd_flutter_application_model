import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator_android/geolocator_android.dart';

/// Starts and stops background location tracking (Android).
///
/// Tracking runs in a foreground service with a notification that cannot
/// be swiped away. It keeps running after the app is removed from recent
/// apps, and starts again after a reboot or an app update.
///
/// Some phone makers (Xiaomi, Huawei, Oppo, Samsung, …) still kill it to
/// save battery: ask for [requestIgnoreBatteryOptimization] and see
/// https://dontkillmyapp.com for the extra steps per brand.
class LocationTracker {
  LocationTracker({
    this.channelId = 'location_tracking',
    this.channelName = 'Location tracking',
    this.flushInterval = const Duration(seconds: 30),
  });

  final String channelId;
  final String channelName;

  /// How often the collected points are sent to the server.
  final Duration flushInterval;

  final StreamController<Position> _positions =
      StreamController<Position>.broadcast();
  final GeolocatorAndroid _geolocator = GeolocatorAndroid();
  bool _initialized = false;

  /// New positions while the app is open (none while it is closed).
  Stream<Position> get positions => _positions.stream;

  /// Call once before [start], e.g. at start-up.
  void init() {
    if (_initialized) return;
    _initialized = true;
    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.addTaskDataCallback(_onTaskData);
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: channelId,
        channelName: channelName,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(
          flushInterval.inMilliseconds,
        ),
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: true,
        // Keep tracking when the app is removed from recent apps.
        stopWithTask: false,
      ),
    );
  }

  void _onTaskData(Object data) {
    if (data is Map<String, dynamic>) {
      _positions.add(Position.fromMap(data));
    }
  }

  Future<bool> get isRunning => FlutterForegroundTask.isRunningService;

  /// Whether the phone's location (GPS) is switched on.
  Future<bool> get isLocationServiceEnabled =>
      _geolocator.isLocationServiceEnabled();

  Future<bool> openLocationSettings() => _geolocator.openLocationSettings();

  Future<bool> get isIgnoringBatteryOptimizations =>
      FlutterForegroundTask.isIgnoringBatteryOptimizations;

  /// Shows the system prompt to let the app run without battery limits.
  Future<bool> requestIgnoreBatteryOptimization() =>
      FlutterForegroundTask.requestIgnoreBatteryOptimization();

  /// Starts the service. [callback] must be a top-level function marked
  /// `@pragma('vm:entry-point')` that calls
  /// `FlutterForegroundTask.setTaskHandler(LocationTaskHandler(...))`.
  ///
  /// Needs the location (all the time) and notification permissions.
  /// Throws when the service could not start.
  Future<void> start({
    required String notificationTitle,
    required String notificationText,
    required void Function() callback,
  }) async {
    init();
    if (await isRunning) return;
    final ServiceRequestResult result =
        await FlutterForegroundTask.startService(
          serviceTypes: const [ForegroundServiceTypes.location],
          notificationTitle: notificationTitle,
          notificationText: notificationText,
          callback: callback,
        );
    if (result case ServiceRequestFailure(:final error)) throw error;
  }

  Future<void> stop() async {
    if (!await isRunning) return;
    final ServiceRequestResult result =
        await FlutterForegroundTask.stopService();
    if (result case ServiceRequestFailure(:final error)) throw error;
  }
}

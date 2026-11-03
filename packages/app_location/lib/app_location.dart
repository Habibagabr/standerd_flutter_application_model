/// Background location tracking for Android: keeps sending the location
/// while the app is closed, removed from recent apps, or after a reboot.
///
/// Depending on this package adds the location, background location and
/// foreground service permissions to the Android app
/// (android/src/main/AndroidManifest.xml). iOS is not supported.
library;

export 'package:flutter_foreground_task/flutter_foreground_task.dart'
    show FlutterForegroundTask;
export 'package:geolocator_android/geolocator_android.dart' show Position;

export 'src/location_buffer.dart';
export 'src/location_task_handler.dart';
export 'src/location_tracker.dart';

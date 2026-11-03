import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator_android/geolocator_android.dart';

import 'location_buffer.dart';

/// Sends a batch of points (`Position.toJson()` maps) to the server. Throws
/// when it fails; the points are kept and sent again later.
typedef LocationSender = Future<void> Function(
  List<Map<String, dynamic>> points,
);

/// Runs inside the foreground service, in its own isolate, while tracking:
/// also after the app is removed from recent apps and after a reboot.
///
/// Every new position is buffered (and passed to the app's UI when it is
/// open); every repeat event of the service sends the buffer in batches.
///
/// It cannot use getIt or anything else set up in the app's main(): the
/// [send] function must build what it needs itself.
class LocationTaskHandler extends TaskHandler {
  LocationTaskHandler({
    required this.send,
    this.distanceFilterMeters = 10,
    this.interval = const Duration(seconds: 10),
    this.batchSize = 100,
    LocationBuffer? buffer,
  }) : buffer = buffer ?? LocationBuffer();

  final LocationSender send;

  /// A new point only after moving this far.
  final int distanceFilterMeters;

  /// How often Android delivers a position at most.
  final Duration interval;
  final int batchSize;
  final LocationBuffer buffer;

  static const String _savedPointsKey = 'app_location.pending_points';

  StreamSubscription<Position>? _positions;
  bool _sending = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    buffer.restore(
      await FlutterForegroundTask.getData<String>(key: _savedPointsKey),
    );
    _positions = GeolocatorAndroid()
        .getPositionStream(
          locationSettings: AndroidSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: distanceFilterMeters,
            intervalDuration: interval,
          ),
        )
        .listen(
          _onPosition,
          // GPS switched off, permission removed: keep the service alive and
          // pick up again when it comes back.
          onError: (Object _) {},
        );
  }

  void _onPosition(Position position) {
    final Map<String, dynamic> point = position.toJson();
    buffer.add(point);
    FlutterForegroundTask.sendDataToMain(point);
    _save();
  }

  @override
  void onRepeatEvent(DateTime timestamp) => flush();

  /// Sends the buffer, batch by batch, until it is empty or a batch fails.
  Future<void> flush() async {
    if (_sending) return;
    _sending = true;
    try {
      while (!buffer.isEmpty) {
        final List<Map<String, dynamic>> batch = buffer.peek(batchSize);
        await send(batch);
        buffer.confirmSent(batch.length);
      }
    } catch (_) {
      // Offline or server down: the points stay for the next repeat event.
    } finally {
      _sending = false;
      await _save();
    }
  }

  Future<void> _save() => FlutterForegroundTask.saveData(
    key: _savedPointsKey,
    value: buffer.toJsonString(),
  );

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    await _positions?.cancel();
    await flush();
  }
}

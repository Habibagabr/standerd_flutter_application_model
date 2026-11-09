import 'dart:async';

import 'package:app_location/app_location.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'location_capability.dart';

@immutable
class LocationTrackingState {
  const LocationTrackingState({
    this.isRunning = false,
    this.isBusy = false,
    this.lastPosition,
  });

  final bool isRunning;

  /// Starting or stopping.
  final bool isBusy;

  /// The newest point while the app is open.
  final Position? lastPosition;

  LocationTrackingState copyWith({
    bool? isRunning,
    bool? isBusy,
    Position? lastPosition,
  }) => LocationTrackingState(
    isRunning: isRunning ?? this.isRunning,
    isBusy: isBusy ?? this.isBusy,
    lastPosition: lastPosition ?? this.lastPosition,
  );
}

/// The tracking switch for the UI. Permissions are asked before [start] by
/// `startTrackingFlow` (location_tracking_card.dart).
class LocationTrackingCubit extends Cubit<LocationTrackingState> {
  LocationTrackingCubit(this._tracker) : super(const LocationTrackingState()) {
    _tracker.init();
    _positions = _tracker.positions.listen(
      (position) => emit(state.copyWith(lastPosition: position)),
    );
    refresh();
  }

  final LocationTracker _tracker;
  late final StreamSubscription<Position> _positions;

  /// Reads whether the service runs (it may have been started at boot).
  Future<void> refresh() async {
    final bool running = await _tracker.isRunning;
    if (!isClosed) emit(state.copyWith(isRunning: running));
  }

  /// Throws when the service could not start.
  Future<void> start({
    required String notificationTitle,
    required String notificationText,
  }) => _busy(() async {
    await _tracker.start(
      notificationTitle: notificationTitle,
      notificationText: notificationText,
      callback: startLocationTrackingTask,
    );
  });

  Future<void> stop() => _busy(_tracker.stop);

  Future<void> _busy(Future<void> Function() action) async {
    if (state.isBusy) return;
    emit(state.copyWith(isBusy: true));
    try {
      await action();
    } finally {
      final bool running = await _tracker.isRunning;
      if (!isClosed) emit(state.copyWith(isBusy: false, isRunning: running));
    }
  }

  @override
  Future<void> close() {
    _positions.cancel();
    return super.close();
  }
}

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../network/connectivity/internet_checker.dart';

enum InternetStatus { connected, disconnected }

/// Watches whether the phone can really reach the internet.
///
/// - Wi-Fi / data switched off: offline at once, no request needed.
/// - Wi-Fi / data switched on: checked with a real request
///   ([InternetChecker]), because a network can be up with no internet.
/// - Re-checked every [onlineInterval] while online (the internet can drop
///   while Wi-Fi stays on) and every [offlineInterval] while offline, so
///   the app notices it is back without the user doing anything.
///
/// Starts as connected so the banner does not flash on launch.
class ConnectivityCubit extends Cubit<InternetStatus> {
  ConnectivityCubit({
    required this._checker,
    required this._networkChanges,
    this.onlineInterval = const Duration(seconds: 15),
    this.offlineInterval = const Duration(seconds: 3),
  }) : super(InternetStatus.connected);

  final InternetChecker _checker;
  final Stream<List<ConnectivityResult>> _networkChanges;
  final Duration onlineInterval;
  final Duration offlineInterval;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _timer;
  Future<bool>? _pending;
  bool _running = false;

  /// Bumped on every network change, so an answer to a check started
  /// before the change is ignored.
  int _generation = 0;

  bool get isConnected => state == InternetStatus.connected;

  /// Starts watching (on launch and when the app comes back to the front).
  void start() {
    if (_running || isClosed) return;
    _running = true;
    _subscription = _networkChanges.listen(_onNetworkChanged);
    check();
  }

  /// Stops watching (when the app goes to the background), to save battery.
  void stop() {
    _running = false;
    _subscription?.cancel();
    _subscription = null;
    _timer?.cancel();
  }

  /// Checks now. Calls made while a check is running share its answer.
  Future<bool> check() => _pending ??= _probe();

  Future<bool> _probe() async {
    final int generation = _generation;
    _timer?.cancel();
    final bool online;
    try {
      online = await _checker.hasInternet();
    } finally {
      if (generation == _generation) _pending = null;
    }
    if (generation == _generation) _set(online);
    return online;
  }

  void _onNetworkChanged(List<ConnectivityResult> networks) {
    _generation++;
    _pending = null;
    if (networks.every((n) => n == ConnectivityResult.none)) {
      _set(false);
    } else {
      check();
    }
  }

  void _set(bool online) {
    if (isClosed) return;
    emit(online ? InternetStatus.connected : InternetStatus.disconnected);
    _timer?.cancel();
    if (_running) {
      _timer = Timer(online ? onlineInterval : offlineInterval, check);
    }
  }

  @override
  Future<void> close() {
    stop();
    return super.close();
  }
}

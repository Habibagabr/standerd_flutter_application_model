import 'dart:async';

import 'package:flutter/foundation.dart';

/// Runs the first call at once, then ignores calls until [interval] passes.
/// Use it where repeats must be dropped, not delayed: double taps on a
/// button, "add to cart" spam, scroll or location events firing many times
/// a second. (For search, where only the last value matters, use Debouncer.)
///
/// ```dart
/// final _throttler = Throttler(interval: const Duration(seconds: 1));
///
/// onPressed: () => _throttler.run(() => cubit.addToCart(item)),
///
/// // Async work: also ignores taps until the request finishes.
/// onPressed: () => _throttler.runAsync(() => cubit.submitOrder()),
///
/// @override
/// void dispose() {
///   _throttler.dispose();
///   super.dispose();
/// }
///
/// ```
/// Ignore any thing after the first api call only no more , after 1 second we will consider the 2nd api
class Throttler {
  Throttler({this.interval = const Duration(seconds: 1)});

  final Duration interval;
  Timer? _timer;
  bool _running = false;

  /// Whether calls are being ignored right now.
  bool get isThrottled => (_timer?.isActive ?? false) || _running;

  /// Runs [action] unless a call ran less than [interval] ago.
  /// Returns whether it ran.
  bool run(VoidCallback action) {
    if (isThrottled) return false;
    _timer = Timer(interval, () {});
    action();
    return true;
  }

  /// Like [run] for async work: calls are ignored until [action] finishes
  /// and at least [interval] has passed since it started, whichever is
  /// later. Returns whether it ran.
  Future<bool> runAsync(Future<void> Function() action) async {
    if (isThrottled) return false;
    _timer = Timer(interval, () {});
    _running = true;
    try {
      await action();
    } finally {
      _running = false;
    }
    return true;
  }

  /// Lets the next call through at once.
  void reset() {
    _timer?.cancel();
    _timer = null;
  }

  /// Call from the owner's dispose.
  void dispose() => reset();
}

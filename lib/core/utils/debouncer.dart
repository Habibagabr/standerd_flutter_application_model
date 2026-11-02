import 'dart:async';

import 'package:flutter/foundation.dart';

class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  /// Runs the waiting action now, e.g. when the user presses search.
  void flush(VoidCallback action) {
    _timer?.cancel();
    _timer = null;
    action();
  }

  /// Drops the waiting action, if any.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Whether an action is waiting to run.
  bool get isPending => _timer?.isActive ?? false;

  /// Call from the owner's dispose so nothing runs after it is gone.
  void dispose() => cancel();
}

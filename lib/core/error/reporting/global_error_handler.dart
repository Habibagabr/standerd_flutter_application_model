import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'error_reporter.dart';

/// Catches every error nothing else caught and sends it to [reporter]:
///
/// 1. Flutter framework errors (build, layout, paint, gestures):
///    [FlutterError.onError].
/// 2. Errors from platform callbacks outside the app's zone (plugins,
///    method channels): [PlatformDispatcher.onError].
/// 3. Asynchronous gaps (a Future or Timer nobody awaited or caught):
///    the [runZonedGuarded] zone the app runs in.
/// 4. Errors that reach the isolate itself: [Isolate.addErrorListener].
///    Isolates you spawn are not covered by 1–3: pass them to
///    [watchIsolate].
///
/// In debug builds Flutter still prints its usual error output.
class GlobalErrorHandler {
  GlobalErrorHandler(this.reporter);

  final ErrorReporter reporter;

  final List<RawReceivePort> _isolatePorts = [];

  /// Runs the app's start-up and [runApp] inside the guarded zone. The
  /// binding must be created inside it, so call
  /// `WidgetsFlutterBinding.ensureInitialized()` in [body], not before.
  void runGuarded(FutureOr<void> Function() body) {
    runZonedGuarded<Future<void>>(() async {
      install();
      await body();
    }, (error, stack) => report(error, stack, reason: 'zone'));
  }

  /// Sets up 1, 2 and 4. [runGuarded] calls it; call it directly only when
  /// running without the zone (tests).
  void install() {
    FlutterError.onError = (FlutterErrorDetails details) {
      // Keeps the red screen / console output in debug.
      FlutterError.presentError(details);
      report(
        details.exception,
        details.stack,
        reason: details.context?.toDescription() ?? 'flutter',
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack, reason: 'platform');
      // Handled: do not also crash the isolate.
      return true;
    };

    watchIsolate(Isolate.current);

    // Release builds show a quiet message instead of the grey error box
    // when a widget fails to build; debug keeps the red screen.
    if (kReleaseMode) ErrorWidget.builder = (_) => const _BuildErrorWidget();
  }

  /// Sends the uncaught errors of [isolate] to the [reporter]. Use it for
  /// isolates you spawn with `Isolate.spawn`. (`Isolate.run` and
  /// `compute` already throw their errors back to the awaiting code.)
  void watchIsolate(Isolate isolate) {
    final RawReceivePort port = RawReceivePort((Object? message) {
      // The isolate sends [error.toString(), stack.toString()].
      final List<Object?> pair = message! as List<Object?>;
      report(
        pair.first ?? 'Unknown isolate error',
        StackTrace.fromString(pair.last as String? ?? ''),
        reason: 'isolate',
      );
    });
    _isolatePorts.add(port);
    isolate.addErrorListener(port.sendPort);
  }

  /// Every uncaught error goes through here, marked fatal.
  void report(Object error, StackTrace? stack, {required String reason}) {
    reporter.recordError(error, stack, fatal: true, reason: reason);
  }

  /// Stops listening to isolates (tests).
  void dispose() {
    for (final RawReceivePort port in _isolatePorts) {
      port.close();
    }
    _isolatePorts.clear();
  }
}

/// Shown in release builds in place of a widget that threw while building.
class _BuildErrorWidget extends StatelessWidget {
  const _BuildErrorWidget();

  @override
  Widget build(BuildContext context) => const Center(
    child: Icon(Icons.error_outline_rounded, color: Colors.grey),
  );
}

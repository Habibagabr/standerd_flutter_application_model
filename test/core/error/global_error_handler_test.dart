import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/error/reporting/error_reporter.dart';
import 'package:standerd_flutter_application_model/core/error/reporting/global_error_handler.dart';

/// Remembers what it was sent.
class RecordingReporter implements ErrorReporter {
  final List<({Object error, bool fatal, String? reason})> errors = [];
  final List<String> logs = [];
  String? userId;

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) async => errors.add((error: error, fatal: fatal, reason: reason));

  @override
  void log(String message) => logs.add(message);

  @override
  Future<void> setUserId(String? id) async => userId = id;
}

/// Throws on everything, like a reporter whose SDK is broken.
class BrokenReporter implements ErrorReporter {
  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) => throw StateError('reporter down');

  @override
  void log(String message) => throw StateError('reporter down');

  @override
  Future<void> setUserId(String? id) => throw StateError('reporter down');
}

/// Runs in a spawned isolate and fails there.
void _failingIsolate(Object? _) => throw StateError('isolate boom');

void main() {
  group('AppErrorReporter', () {
    test('sends to every reporter, even when one is broken', () async {
      final recording = RecordingReporter();
      final app = AppErrorReporter(reporters: [BrokenReporter(), recording]);

      await app.recordError(StateError('x'), null, reason: 'test');
      app.log('opened home');
      await app.setUserId('7');

      expect(recording.errors.single.reason, 'test');
      expect(recording.logs, ['opened home']);
      expect(recording.userId, '7');
    });

    test('a reporter added later gets the current user', () async {
      final app = AppErrorReporter(reporters: []);
      await app.setUserId('7');

      final late = RecordingReporter();
      app.add(late);
      await pumpEventQueue();
      expect(late.userId, '7');

      app.add(late);
      expect(app.reporters, hasLength(1), reason: 'added once only');
    });
  });

  group('GlobalErrorHandler', () {
    late RecordingReporter reporter;
    late GlobalErrorHandler handler;
    late FlutterExceptionHandler? originalFlutterOnError;
    late bool Function(Object, StackTrace)? originalPlatformOnError;

    setUp(() {
      originalFlutterOnError = FlutterError.onError;
      originalPlatformOnError = PlatformDispatcher.instance.onError;
      reporter = RecordingReporter();
      handler = GlobalErrorHandler(reporter);
    });

    tearDown(() {
      FlutterError.onError = originalFlutterOnError;
      PlatformDispatcher.instance.onError = originalPlatformOnError;
      handler.dispose();
    });

    test('catches Flutter framework errors', () {
      handler.install();
      // Keep the test output clean: the handler also prints the error.
      final printer = debugPrint;
      debugPrint = (message, {wrapWidth}) {};
      try {
        FlutterError.onError!(
          FlutterErrorDetails(
            exception: StateError('build failed'),
            stack: StackTrace.current,
          ),
        );
      } finally {
        debugPrint = printer;
      }

      expect(reporter.errors.single.error, isA<StateError>());
      expect(reporter.errors.single.fatal, isTrue);
    });

    test('catches platform errors and marks them handled', () {
      handler.install();
      final bool handled = PlatformDispatcher.instance.onError!(
        StateError('plugin failed'),
        StackTrace.current,
      );
      expect(handled, isTrue);
      expect(reporter.errors.single.reason, 'platform');
    });

    test('catches errors in asynchronous gaps', () async {
      final Completer<void> done = Completer<void>();
      handler.runGuarded(() {
        // Nobody awaits or catches this future.
        Future<void>.delayed(
          Duration.zero,
          () => throw StateError('forgotten future'),
        );
        Timer(const Duration(milliseconds: 10), done.complete);
      });
      await done.future;

      expect(reporter.errors.single.reason, 'zone');
      expect(
        reporter.errors.single.error,
        isA<StateError>().having(
          (e) => e.message,
          'message',
          'forgotten future',
        ),
      );
    });

    test('catches errors in a watched isolate', () async {
      final Isolate isolate = await Isolate.spawn(
        _failingIsolate,
        null,
        paused: true,
        errorsAreFatal: true,
      );
      handler.watchIsolate(isolate);
      final ReceivePort exit = ReceivePort();
      isolate
        ..addOnExitListener(exit.sendPort)
        ..resume(isolate.pauseCapability!);
      await exit.first;
      await pumpEventQueue();

      expect(reporter.errors.single.reason, 'isolate');
      expect(reporter.errors.single.error.toString(), contains('isolate boom'));
    });
  });
}

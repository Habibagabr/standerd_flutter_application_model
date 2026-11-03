import 'package:flutter/foundation.dart';

/// Somewhere errors are sent: the console, Crashlytics, Sentry, …
abstract interface class ErrorReporter {
  /// [fatal] marks an error nothing caught (it reached the global handler).
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  });

  /// A breadcrumb shown with the next error report.
  void log(String message);

  /// Ties the next reports to a user id (null after logout). Ids only:
  /// no emails or names.
  Future<void> setUserId(String? id);
}

/// Prints errors in debug builds; silent in release.
class ConsoleErrorReporter implements ErrorReporter {
  const ConsoleErrorReporter();

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) async {
    if (!kDebugMode) return;
    debugPrint(
      '${fatal ? 'UNCAUGHT' : 'Caught'} error${reason == null ? '' : ' ($reason)'}: $error',
    );
    if (stack != null) debugPrintStack(stackTrace: stack);
  }

  @override
  void log(String message) {
    if (kDebugMode) debugPrint('[log] $message');
  }

  @override
  Future<void> setUserId(String? id) async {}
}

/// The app's one reporter: passes everything to every reporter added.
///
/// Starts with the console only; services like Crashlytics [add]
/// themselves once they are ready. A reporter that fails never stops the
/// others, and never throws back into the code that reported.
class AppErrorReporter implements ErrorReporter {
  AppErrorReporter({
    List<ErrorReporter> reporters = const [ConsoleErrorReporter()],
  }) : _reporters = [...reporters];

  final List<ErrorReporter> _reporters;
  String? _userId;

  List<ErrorReporter> get reporters => List.unmodifiable(_reporters);

  /// Adds [reporter] and gives it the current user.
  void add(ErrorReporter reporter) {
    if (_reporters.contains(reporter)) return;
    _reporters.add(reporter);
    if (_userId != null) _guard(() => reporter.setUserId(_userId));
  }

  void remove(ErrorReporter reporter) => _reporters.remove(reporter);

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) => _all((r) => r.recordError(error, stack, fatal: fatal, reason: reason));

  @override
  void log(String message) {
    for (final ErrorReporter reporter in [..._reporters]) {
      try {
        reporter.log(message);
      } catch (_) {}
    }
  }

  @override
  Future<void> setUserId(String? id) {
    _userId = id;
    return _all((r) => r.setUserId(id));
  }

  Future<void> _all(Future<void> Function(ErrorReporter reporter) send) =>
      Future.wait([
        for (final r in [..._reporters]) _guard(() => send(r)),
      ]);

  /// A broken reporter must not crash the app or hide the real error.
  static Future<void> _guard(Future<void> Function() send) async {
    try {
      await send();
    } catch (error) {
      if (kDebugMode) debugPrint('Error reporter failed: $error');
    }
  }
}

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../config/firebase_config.dart';
import '../../error/reporting/error_reporter.dart';
import '../firebase_module.dart';

/// Firebase Crashlytics. Once started it joins the [AppErrorReporter], so
/// everything the GlobalErrorHandler catches (and every error the app
/// reports itself) reaches Crashlytics. Native crashes are caught by the
/// Crashlytics SDK on its own.
///
/// Debug builds do not send reports, so the dashboard shows real users only.
class CrashReportingModule implements FirebaseModule, ErrorReporter {
  CrashReportingModule({
    required this._appReporter,
    FirebaseCrashlytics Function()? crashlytics,
  }) : _crashlyticsFactory =
           crashlytics ?? (() => FirebaseCrashlytics.instance);

  final AppErrorReporter _appReporter;
  final FirebaseCrashlytics Function() _crashlyticsFactory;

  // Only reachable after Firebase.initializeApp.
  late final FirebaseCrashlytics _crashlytics = _crashlyticsFactory();

  @override
  String get name => 'crashReporting';

  @override
  bool isEnabled(FirebaseConfig config) => config.crashReportingEnabled;

  @override
  Future<void> initialize() async {
    await _crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    _appReporter.add(this);
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) => _crashlytics.recordError(error, stack, reason: reason, fatal: fatal);

  @override
  void log(String message) => _crashlytics.log(message);

  @override
  Future<void> setUserId(String? id) =>
      _crashlytics.setUserIdentifier(id ?? '');
}

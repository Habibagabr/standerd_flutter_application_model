import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../config/firebase_config.dart';
import '../error/reporting/error_reporter.dart';
import 'firebase_module.dart';

typedef FirebaseAppInitializer = Future<void> Function(
  FirebaseOptions? options,
);

/// Starts Firebase and its enabled [modules], or does nothing at all when
/// `config/<env>.json` has `firebaseEnabled: false`.
///
/// Firebase failing never stops the app: the error is reported and the app
/// runs without it.
class AppFirebaseService {
  AppFirebaseService({
    required this.config,
    required this._modules,
    required this._reporter,
    FirebaseAppInitializer? initializeApp,
  }) : _initializeApp = initializeApp ?? _initializeFirebaseApp;

  final FirebaseConfig config;
  final List<FirebaseModule> _modules;
  final ErrorReporter _reporter;
  final FirebaseAppInitializer _initializeApp;

  final List<FirebaseModule> _started = [];
  Future<void>? _initializing;
  bool _isReady = false;

  /// True once `Firebase.initializeApp` succeeded.
  bool get isReady => _isReady;

  /// The names of the modules that started, in order.
  List<String> get startedModules => [for (final m in _started) m.name];

  /// Runs once; later calls wait for the first.
  Future<void> initialize() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    if (!config.enabled) return;
    try {
      await _initializeApp(optionsFor(config));
      _isReady = true;
    } catch (error, stack) {
      await _reporter.recordError(
        error,
        stack,
        reason: 'Firebase.initializeApp',
      );
      return;
    }
    // In list order: put crash reporting first so it sees the others fail.
    for (final FirebaseModule module in _modules) {
      if (!module.isEnabled(config)) continue;
      try {
        await module.initialize();
        _started.add(module);
        _reporter.log('Firebase module started: ${module.name}');
      } catch (error, stack) {
        await _reporter.recordError(
          error,
          stack,
          reason: 'Firebase module ${module.name}',
        );
      }
    }
  }

  /// The running module of type [T], or null when it is switched off in the
  /// config or failed to start. Callers must handle null:
  ///
  /// ```dart
  /// getIt<AppFirebaseService>().module<PushNotificationsModule>()?.registrationId;
  /// ```
  T? module<T extends FirebaseModule>() => _started.whereType<T>().firstOrNull;

  /// The project keys from the config for this platform, or null to use the
  /// native google-services.json / GoogleService-Info.plist.
  static FirebaseOptions? optionsFor(FirebaseConfig config) {
    if (!config.hasInlineOptions) return null;
    final bool apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    String? orNull(String value) => value.isEmpty ? null : value;
    return FirebaseOptions(
      apiKey: apple ? config.iosApiKey : config.androidApiKey,
      appId: apple ? config.iosAppId : config.androidAppId,
      messagingSenderId: config.messagingSenderId,
      projectId: config.projectId,
      storageBucket: orNull(config.storageBucket),
      iosBundleId: apple ? orNull(config.iosBundleId) : null,
    );
  }

  static Future<void> _initializeFirebaseApp(FirebaseOptions? options) =>
      Firebase.initializeApp(options: options);
}

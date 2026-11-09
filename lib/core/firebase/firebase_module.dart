import '../config/firebase_config.dart';

/// One Firebase service (push notifications, crash reporting, analytics,
/// remote config, …).
///
/// To add a service later:
/// 1. Add its flag to `config/<env>.json` and [FirebaseConfig].
/// 2. Write a class that implements [FirebaseModule].
/// 3. Add it to the `modules` list in `injection.dart`.
///
/// [AppFirebaseService] starts it only when Firebase and its flag are on, after
/// `Firebase.initializeApp`, so [initialize] may use the plugin's
/// `instance`. A module that fails to start is reported and skipped; the
/// others still start.
abstract interface class FirebaseModule {
  /// For logs and error reports.
  String get name;

  bool isEnabled(FirebaseConfig config);

  Future<void> initialize();
}

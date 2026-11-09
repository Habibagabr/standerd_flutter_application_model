import 'package:flutter/foundation.dart';

/// The Firebase part of `config/<env>.json`.
///
/// `firebaseEnabled` is the master switch: when it is false no Firebase
/// code runs at all, whatever the other flags say. Each service then has
/// its own flag, so a build can use push notifications without crash
/// reporting, or the other way round.
///
/// The project keys are optional. Leave `firebaseProjectId` empty to use
/// the native files instead (google-services.json /
/// GoogleService-Info.plist).
@immutable
class FirebaseConfig {
  const FirebaseConfig({
    this.enabled = false,
    this.pushNotifications = false,
    this.crashReporting = false,
    this.projectId = '',
    this.messagingSenderId = '',
    this.storageBucket = '',
    this.androidApiKey = '',
    this.androidAppId = '',
    this.iosApiKey = '',
    this.iosAppId = '',
    this.iosBundleId = '',
  });

  /// Firebase switched off: the default for builds without it.
  static const FirebaseConfig disabled = FirebaseConfig();

  factory FirebaseConfig.fromEnvironment() => const FirebaseConfig(
    enabled: bool.fromEnvironment('firebaseEnabled'),
    pushNotifications: bool.fromEnvironment('pushNotificationsEnabled'),
    crashReporting: bool.fromEnvironment('crashReportingEnabled'),
    projectId: String.fromEnvironment('firebaseProjectId'),
    messagingSenderId: String.fromEnvironment('firebaseMessagingSenderId'),
    storageBucket: String.fromEnvironment('firebaseStorageBucket'),
    androidApiKey: String.fromEnvironment('firebaseAndroidApiKey'),
    androidAppId: String.fromEnvironment('firebaseAndroidAppId'),
    iosApiKey: String.fromEnvironment('firebaseIosApiKey'),
    iosAppId: String.fromEnvironment('firebaseIosAppId'),
    iosBundleId: String.fromEnvironment('firebaseIosBundleId'),
  );

  /// From the decoded JSON of a config file (used by tests and tools).
  factory FirebaseConfig.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key] as String? ?? '';
    bool flag(String key) => json[key] as bool? ?? false;
    return FirebaseConfig(
      enabled: flag('firebaseEnabled'),
      pushNotifications: flag('pushNotificationsEnabled'),
      crashReporting: flag('crashReportingEnabled'),
      projectId: text('firebaseProjectId'),
      messagingSenderId: text('firebaseMessagingSenderId'),
      storageBucket: text('firebaseStorageBucket'),
      androidApiKey: text('firebaseAndroidApiKey'),
      androidAppId: text('firebaseAndroidAppId'),
      iosApiKey: text('firebaseIosApiKey'),
      iosAppId: text('firebaseIosAppId'),
      iosBundleId: text('firebaseIosBundleId'),
    );
  }

  final bool enabled;
  final bool pushNotifications;
  final bool crashReporting;

  final String projectId;
  final String messagingSenderId;
  final String storageBucket;
  final String androidApiKey;
  final String androidAppId;
  final String iosApiKey;
  final String iosAppId;
  final String iosBundleId;

  bool get pushNotificationsEnabled => enabled && pushNotifications;

  bool get crashReportingEnabled => enabled && crashReporting;

  /// True when the project keys are in the JSON; false means the native
  /// google-services.json / GoogleService-Info.plist are used.
  bool get hasInlineOptions => projectId.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is FirebaseConfig &&
      other.enabled == enabled &&
      other.pushNotifications == pushNotifications &&
      other.crashReporting == crashReporting &&
      other.projectId == projectId &&
      other.messagingSenderId == messagingSenderId &&
      other.storageBucket == storageBucket &&
      other.androidApiKey == androidApiKey &&
      other.androidAppId == androidAppId &&
      other.iosApiKey == iosApiKey &&
      other.iosAppId == iosAppId &&
      other.iosBundleId == iosBundleId;

  @override
  int get hashCode => Object.hash(
    enabled,
    pushNotifications,
    crashReporting,
    projectId,
    messagingSenderId,
    storageBucket,
    androidApiKey,
    androidAppId,
    iosApiKey,
    iosAppId,
    iosBundleId,
  );

  // No keys: they end up in logs.
  @override
  String toString() =>
      'FirebaseConfig(enabled: $enabled, push: $pushNotificationsEnabled, '
      'crashReporting: $crashReportingEnabled, project: '
      '${hasInlineOptions ? projectId : 'native files'})';
}

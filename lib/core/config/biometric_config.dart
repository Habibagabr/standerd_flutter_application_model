import 'package:flutter/foundation.dart';

/// The biometric part of `config/<env>.json`.
///
/// `biometricEnabled: false` hides everything biometric: no login button,
/// no setting, no app lock. When true, each user still chooses to turn it
/// on.
@immutable
class BiometricConfig {
  const BiometricConfig({
    this.enabled = false,
    this.lockAfter = const Duration(seconds: 30),
  });

  static const BiometricConfig disabled = BiometricConfig();

  /// Without an env file (a plain run) the build is dev, so it gets dev's
  /// values: biometrics on, locked after 5 s away.
  factory BiometricConfig.fromEnvironment() => const BiometricConfig(
    enabled: bool.fromEnvironment('biometricEnabled', defaultValue: true),
    lockAfter: Duration(
      seconds: int.fromEnvironment('appLockAfterSeconds', defaultValue: 5),
    ),
  );

  factory BiometricConfig.fromJson(Map<String, dynamic> json) =>
      BiometricConfig(
        enabled: json['biometricEnabled'] as bool? ?? false,
        lockAfter: Duration(seconds: json['appLockAfterSeconds'] as int? ?? 30),
      );

  final bool enabled;

  /// How long the app may be in the background before it locks. Zero locks
  /// it every time.
  final Duration lockAfter;

  @override
  bool operator ==(Object other) =>
      other is BiometricConfig &&
      other.enabled == enabled &&
      other.lockAfter == lockAfter;

  @override
  int get hashCode => Object.hash(enabled, lockAfter);

  @override
  String toString() =>
      'BiometricConfig(enabled: $enabled, lockAfter: ${lockAfter.inSeconds}s)';
}

import 'package:flutter/foundation.dart';

import 'auth_config.dart';
import 'biometric_config.dart';
import 'ssl_config.dart';
import 'firebase_config.dart';

export 'auth_config.dart';
export 'biometric_config.dart';
export 'firebase_config.dart';
export 'ssl_config.dart';

/// Which server set the build talks to.
enum AppEnvironment { dev, stage, prod }

/// How the API authenticates requests.
enum TokenStrategy {
  /// A short-lived access token plus a refresh token to renew it.
  accessRefresh,

  /// One token, used until it expires; then the user logs in again.
  single,
}

@immutable
class EnvConfig {
  const EnvConfig({
    required this.environment,
    required this.baseUrl,
    required this.tokenStrategy,
    this.firebase = FirebaseConfig.disabled,
    this.biometric = BiometricConfig.disabled,
    this.auth = AuthConfig.defaults,
    this.ssl = SslConfig.disabled,
  });

  factory EnvConfig.fromEnvironment() => EnvConfig.fromValues(
    environment: const String.fromEnvironment(
      'environment',
      defaultValue: 'dev',
    ),
    baseUrl: const String.fromEnvironment(
      'baseUrl',
      defaultValue: 'https://dev-api.example.com',
    ),
    tokenStrategy: const String.fromEnvironment(
      'tokenStrategy',
      defaultValue: 'single',
    ),
    firebase: FirebaseConfig.fromEnvironment(),
    biometric: BiometricConfig.fromEnvironment(),
    auth: AuthConfig.fromEnvironment(),
    ssl: SslConfig.fromEnvironment(),
  );

  /// Builds a config from the raw JSON strings.
  factory EnvConfig.fromValues({
    required String environment,
    required String baseUrl,
    required String tokenStrategy,
    FirebaseConfig firebase = FirebaseConfig.disabled,
    BiometricConfig biometric = BiometricConfig.disabled,
    AuthConfig auth = AuthConfig.defaults,
    SslConfig ssl = SslConfig.disabled,
  }) {
    final String url = _parseUrl(baseUrl);
    // Pinning an https:// API with no pins fails here, at launch.
    ssl.checkFor(url);
    return EnvConfig(
      environment: _parse(AppEnvironment.values, 'environment', environment),
      baseUrl: url,
      tokenStrategy: _parse(
        TokenStrategy.values,
        'tokenStrategy',
        tokenStrategy,
      ),
      firebase: firebase,
      biometric: biometric,
      auth: auth,
      ssl: ssl,
    );
  }

  final AppEnvironment environment;

  /// The API server, e.g. https://api.example.com. Every request path is
  /// relative to it.
  final String baseUrl;

  final TokenStrategy tokenStrategy;

  /// Whether Firebase, push notifications and crash reporting are on.
  final FirebaseConfig firebase;

  /// Whether biometric login and the app lock are offered.
  final BiometricConfig biometric;

  /// Sign up, forgot password and one-time codes: which the app has.
  final AuthConfig auth;

  /// SSL pinning for the API; off by itself for an http:// [baseUrl].
  final SslConfig ssl;

  /// Pinning really applies: on in the env and [baseUrl] is HTTPS.
  bool get usesSslPinning => ssl.isActiveFor(baseUrl);

  bool get isDev => environment == AppEnvironment.dev;

  bool get isStage => environment == AppEnvironment.stage;

  bool get isProd => environment == AppEnvironment.prod;

  bool get usesRefreshToken => tokenStrategy == TokenStrategy.accessRefresh;

  static String _parseUrl(String value) {
    final Uri? uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw ArgumentError.value(value, 'baseUrl', 'must be a full URL');
    }
    return value;
  }

  static T _parse<T extends Enum>(List<T> values, String key, String value) {
    for (final T option in values) {
      if (option.name == value) return option;
    }
    throw ArgumentError.value(
      value,
      key,
      'must be one of ${values.map((option) => option.name).join(', ')}',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EnvConfig &&
      other.environment == environment &&
      other.baseUrl == baseUrl &&
      other.tokenStrategy == tokenStrategy &&
      other.firebase == firebase &&
      other.biometric == biometric &&
      other.auth == auth &&
      other.ssl == ssl;

  @override
  int get hashCode => Object.hash(
    environment,
    baseUrl,
    tokenStrategy,
    firebase,
    biometric,
    auth,
    ssl,
  );

  @override
  String toString() =>
      'EnvConfig(${environment.name}, $baseUrl, tokenStrategy: ${tokenStrategy.name}, $firebase, $biometric, $auth, $ssl)';
}

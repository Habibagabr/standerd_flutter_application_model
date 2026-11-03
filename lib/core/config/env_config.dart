import 'package:flutter/foundation.dart';

import 'firebase_config.dart';

export 'firebase_config.dart';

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
  );

  /// Builds a config from the raw JSON strings.
  factory EnvConfig.fromValues({
    required String environment,
    required String baseUrl,
    required String tokenStrategy,
    FirebaseConfig firebase = FirebaseConfig.disabled,
  }) => EnvConfig(
    environment: _parse(AppEnvironment.values, 'environment', environment),
    baseUrl: _parseUrl(baseUrl),
    tokenStrategy: _parse(TokenStrategy.values, 'tokenStrategy', tokenStrategy),
    firebase: firebase,
  );

  final AppEnvironment environment;

  /// The API server, e.g. https://api.example.com. Every request path is
  /// relative to it.
  final String baseUrl;

  final TokenStrategy tokenStrategy;

  /// Whether Firebase, push notifications and crash reporting are on.
  final FirebaseConfig firebase;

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
      other.firebase == firebase;

  @override
  int get hashCode =>
      Object.hash(environment, baseUrl, tokenStrategy, firebase);

  @override
  String toString() =>
      'EnvConfig(${environment.name}, $baseUrl, tokenStrategy: ${tokenStrategy.name}, $firebase)';
}

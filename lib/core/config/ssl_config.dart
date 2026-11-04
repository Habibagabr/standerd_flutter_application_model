import 'dart:convert';

import 'package:flutter/foundation.dart';

/// SSL pinning, from `config/<env>.json`: the app talks to the API only if
/// its certificate carries one of [pins] (the SHA-256 of its public key).
///
/// Pinning needs HTTPS: with an `http://` baseUrl it is off by itself,
/// whatever `sslPinningEnabled` says ([isActiveFor]).
///
/// Get a pin from the server (put two: the current key and a backup):
///
/// ```
/// openssl s_client -connect api.example.com:443 -servername api.example.com </dev/null \
///   | openssl x509 -pubkey -noout \
///   | openssl pkey -pubin -outform der \
///   | openssl dgst -sha256 -binary | openssl enc -base64
/// ```
@immutable
class SslConfig {
  const SslConfig({this.pinningEnabled = false, this.pins = const []});

  static const SslConfig disabled = SslConfig();

  factory SslConfig.fromEnvironment() => SslConfig.fromValues(
    pinningEnabled: const bool.fromEnvironment('sslPinningEnabled'),
    pins: const String.fromEnvironment('sslPins'),
  );

  factory SslConfig.fromJson(Map<String, dynamic> json) => SslConfig.fromValues(
    pinningEnabled: json['sslPinningEnabled'] as bool? ?? false,
    pins: json['sslPins'] as String? ?? '',
  );

  /// [pins] is comma separated: "sha256/AAAA…=,sha256/BBBB…=". Each must be
  /// a base64 SHA-256 (32 bytes); a wrong one fails at launch.
  factory SslConfig.fromValues({
    required bool pinningEnabled,
    required String pins,
  }) => SslConfig(
    pinningEnabled: pinningEnabled,
    pins: [
      for (final String pin in pins.split(','))
        if (pin.trim().isNotEmpty) _parsePin(pin.trim()),
    ],
  );

  final bool pinningEnabled;

  /// The SHA-256 hashes of the accepted public keys, base64.
  final List<String> pins;

  /// Pinning applies to [baseUrl]: on, and an HTTPS address.
  bool isActiveFor(String baseUrl) =>
      pinningEnabled && Uri.parse(baseUrl).isScheme('https');

  /// An HTTPS env that turns pinning on must say what to pin.
  void checkFor(String baseUrl) {
    if (isActiveFor(baseUrl) && pins.isEmpty) {
      throw ArgumentError.value(
        '',
        'sslPins',
        'is empty, but sslPinningEnabled is true for $baseUrl',
      );
    }
  }

  static String _parsePin(String pin) {
    final String hash = pin.startsWith('sha256/') ? pin.substring(7) : pin;
    try {
      if (base64.decode(hash).length == 32) return hash;
    } on FormatException {
      // Falls through to the error below.
    }
    throw ArgumentError.value(
      pin,
      'sslPins',
      'must be "sha256/" and the base64 SHA-256 of a public key',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SslConfig &&
      other.pinningEnabled == pinningEnabled &&
      listEquals(other.pins, pins);

  @override
  int get hashCode => Object.hash(pinningEnabled, Object.hashAll(pins));

  @override
  String toString() =>
      'SslConfig(pinning: $pinningEnabled, ${pins.length} pins)';
}

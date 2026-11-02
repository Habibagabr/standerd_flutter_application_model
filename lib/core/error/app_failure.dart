import 'package:flutter/foundation.dart';

import 'api_error_type.dart';

@immutable
class AppFailure implements Exception {
  const AppFailure({
    required this.type,
    required this.message,
    this.statusCode,
    this.serverMessage,
  });

  final ApiErrorType type;

  /// Translated text for [type], in English or Arabic.
  final String message;

  /// The HTTP status code, when the server answered.
  final int? statusCode;

  /// The server's own text from the response body ("message" / "error"),
  /// if it sent one. Not translated; show it only if your API localizes it.
  final String? serverMessage;

  /// The user must log in again.
  bool get isUnauthorized => type == ApiErrorType.unauthorized;

  /// No connection or too slow: worth a Retry button.
  bool get isConnectionProblem =>
      type == ApiErrorType.noInternet || type == ApiErrorType.timeout;

  @override
  bool operator ==(Object other) =>
      other is AppFailure &&
      other.type == type &&
      other.message == message &&
      other.statusCode == statusCode &&
      other.serverMessage == serverMessage;

  @override
  int get hashCode => Object.hash(type, message, statusCode, serverMessage);

  @override
  String toString() => message;
}

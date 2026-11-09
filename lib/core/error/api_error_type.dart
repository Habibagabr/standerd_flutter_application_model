/// What went wrong with a request, decided from Dio's error and the HTTP
/// status code.
enum ApiErrorType {
  /// No connection to the server (offline, DNS, refused).
  noInternet,

  /// Connecting, sending or receiving took too long (or HTTP 408).
  timeout,

  /// The server's SSL certificate was rejected.
  badCertificate,

  /// The request was cancelled by the app.
  cancelled,

  /// 400, and any other 4xx without its own type.
  badRequest,

  /// 401: not logged in, or the session expired.
  unauthorized,

  /// 403: logged in but not allowed.
  forbidden,

  /// 404.
  notFound,

  /// 409: already exists.
  conflict,

  /// 422: the data sent did not pass the server's validation.
  validation,

  /// 429.
  tooManyRequests,

  /// 500, and any other 5xx without its own type.
  server,

  /// 502, 503, 504: the server is down or overloaded.
  serviceUnavailable,

  /// Anything else.
  unknown;

  /// The type for an HTTP [statusCode].
  static ApiErrorType fromStatusCode(int? statusCode) => switch (statusCode) {
    400 => badRequest,
    401 => unauthorized,
    403 => forbidden,
    404 => notFound,
    408 => timeout,
    409 => conflict,
    422 => validation,
    429 => tooManyRequests,
    502 || 503 || 504 => serviceUnavailable,
    final int code when code >= 500 && code < 600 => server,
    final int code when code >= 400 && code < 500 => badRequest,
    _ => unknown,
  };
}

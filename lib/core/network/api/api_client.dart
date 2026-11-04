import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../error/error.dart';
import 'api_result.dart';

/// Reads the answer's JSON into what the caller wants.
typedef JsonParser<T> = T Function(Object? json);

/// The one way the app calls its API. Every call:
///
/// - takes a **required** [CancelToken]: the screen cubit's
///   (`cancelToken`, cancelled when the screen closes) or [CancelScope.app];
/// - **never throws**: network and HTTP errors come back as an
///   [ApiFailure] mapped by [ErrorHandler] (translated message, error
///   type), a cancel as an [ApiFailure] with `isCancelled`;
/// - parses the answer with [JsonParser]. A parser that throws is a bug in
///   the app, not a server error: it is reported (Crashlytics) and comes
///   back as an [ApiFailure] of type unknown.
///
/// ```dart
/// class TicketsRepository {
///   TicketsRepository(this._api);
///   final ApiClient _api;
///
///   Future<ApiResult<List<Ticket>>> getTickets({
///     required CancelToken cancelToken,
///     int page = 1,
///   }) => _api.get(
///     '/tickets',
///     cancelToken: cancelToken,
///     query: {'page': page},
///     parse: (json) => [
///       for (final item in (json! as Map)['data'] as List)
///         Ticket.fromJson(item as Map<String, dynamic>),
///     ],
///   );
/// }
/// ```
///
/// Uploads with progress, downloads and streams keep using Dio directly
/// (see app_upload's DioFileUploader); they have their own cancel rules.
class ApiClient {
  ApiClient(this._dio, {this._reporter});

  final Dio _dio;
  final ErrorReporter? _reporter;

  /// For answers with no body to read (204, or a body you ignore).
  static void ignoreBody(Object? _) {}

  Future<ApiResult<T>> get<T>(
    String path, {
    required CancelToken cancelToken,
    required JsonParser<T> parse,
    Map<String, dynamic>? query,
    Options? options,
  }) => _send(
    'GET',
    path,
    cancelToken: cancelToken,
    parse: parse,
    query: query,
    options: options,
  );

  Future<ApiResult<T>> post<T>(
    String path, {
    required CancelToken cancelToken,
    required JsonParser<T> parse,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
  }) => _send(
    'POST',
    path,
    cancelToken: cancelToken,
    parse: parse,
    data: data,
    query: query,
    options: options,
  );

  Future<ApiResult<T>> put<T>(
    String path, {
    required CancelToken cancelToken,
    required JsonParser<T> parse,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
  }) => _send(
    'PUT',
    path,
    cancelToken: cancelToken,
    parse: parse,
    data: data,
    query: query,
    options: options,
  );

  Future<ApiResult<T>> patch<T>(
    String path, {
    required CancelToken cancelToken,
    required JsonParser<T> parse,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
  }) => _send(
    'PATCH',
    path,
    cancelToken: cancelToken,
    parse: parse,
    data: data,
    query: query,
    options: options,
  );

  Future<ApiResult<T>> delete<T>(
    String path, {
    required CancelToken cancelToken,
    required JsonParser<T> parse,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
  }) => _send(
    'DELETE',
    path,
    cancelToken: cancelToken,
    parse: parse,
    data: data,
    query: query,
    options: options,
  );

  Future<ApiResult<T>> _send<T>(
    String method,
    String path, {
    required CancelToken cancelToken,
    required JsonParser<T> parse,
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.request<Object?>(
        path,
        data: data,
        queryParameters: query,
        cancelToken: cancelToken,
        options: (options ?? Options()).copyWith(method: method),
      );
    } catch (error) {
      // Network, timeout, HTTP status, TLS / pinning, cancel.
      return ApiFailure(ErrorHandler.handle(error));
    }

    try {
      return ApiSuccess(parse(response.data));
    } catch (error, stack) {
      // The answer did not have the shape the app expects: a bug to fix,
      // so it is reported, not hidden as "server error".
      if (kDebugMode) debugPrint('Could not parse $method $path: $error');
      _reporter?.recordError(error, stack, reason: 'parse $method $path');
      return ApiFailure(ErrorHandler.handle(error));
    }
  }
}

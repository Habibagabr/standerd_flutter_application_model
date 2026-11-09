import 'package:flutter/foundation.dart';

import '../../error/error.dart';

/// The outcome of a request: never thrown, always returned. A `switch`
/// must handle both cases:
///
/// ```dart
/// switch (await repository.getTickets(cancelToken: cancelToken)) {
///   case ApiSuccess(:final data): emit(TicketsLoaded(data));
///   case ApiFailure(:final failure): emit(TicketsError(failure.message));
/// }
/// ```
///
/// Inside a cubit with [CancelOnClose], `handle(result, ...)` does this and
/// drops cancelled requests for you.
@immutable
sealed class ApiResult<T> {
  const ApiResult();

  /// Runs [body] and turns anything it throws into an [ApiFailure] (mapped
  /// by [ErrorHandler]). For repository code that is not a single
  /// [ApiClient] call, e.g. two calls in a row or local work.
  static Future<ApiResult<T>> guard<T>(Future<T> Function() body) async {
    try {
      return ApiSuccess(await body());
    } catch (error) {
      return ApiFailure(ErrorHandler.handle(error));
    }
  }

  /// The data, or null for a failure.
  T? get dataOrNull => switch (this) {
    ApiSuccess(:final data) => data,
    ApiFailure() => null,
  };

  /// The same result with the data changed by [convert].
  ApiResult<R> map<R>(R Function(T data) convert) => switch (this) {
    ApiSuccess(:final data) => ApiSuccess(convert(data)),
    ApiFailure(:final failure) => ApiFailure(failure),
  };

  /// Continues with [next] only after a success: chains requests without
  /// checking each result by hand.
  Future<ApiResult<R>> then<R>(
    Future<ApiResult<R>> Function(T data) next,
  ) async => switch (this) {
    ApiSuccess(:final data) => next(data),
    ApiFailure(:final failure) => ApiFailure(failure),
  };
}

final class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);

  final T data;

  @override
  String toString() => 'ApiSuccess($data)';
}

final class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.failure);

  /// Translated, ready to show ([AppFailure.message]).
  final AppFailure failure;

  /// Cancelled on purpose (e.g. its screen closed): not an error to show.
  bool get isCancelled => failure.type == ApiErrorType.cancelled;

  @override
  String toString() => 'ApiFailure(${failure.type.name})';
}

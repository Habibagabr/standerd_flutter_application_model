import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../error/error.dart';
import '../network/api/api_result.dart';

/// For every screen cubit: its requests are cancelled when the cubit
/// closes, i.e. when its screen is popped (`BlocProvider(create: ...)`
/// closes it).
///
/// ```dart
/// class TicketsCubit extends Cubit<TicketsState> with CancelOnClose {
///   Future<void> load() async {
///     emit(const TicketsLoading());
///     handle(
///       await _repository.getTickets(cancelToken: cancelToken),
///       onSuccess: (tickets) => emit(TicketsLoaded(tickets)),
///       onFailure: (failure) => emit(TicketsError(failure.message)),
///     );
///   }
/// }
/// ```
///
/// Not for app-wide cubits kept in getIt (they never close): those pass
/// `CancelScope.app`.
mixin BasicCubit<S> on Cubit<S> {
  final CancelToken _token = CancelToken();
  final Map<Object, CancelToken> _latest = {};

  /// Pass it to every request of this cubit.
  CancelToken get cancelToken => _token;

  /// A token for "only the latest" requests, e.g. search: asking for the
  /// same [key] again cancels the previous one, so old results never
  /// arrive after new ones. Also cancelled on close.
  CancelToken cancelTokenFor(Object key) {
    _latest.remove(key)?.cancel('replaced by a newer request');
    return _latest[key] = CancelToken();
  }

  /// Calls [onSuccess] or [onFailure], and nothing at all when the request
  /// was cancelled or the cubit is already closed: leaving a screen never
  /// shows "request cancelled". [messages] replaces the text of some
  /// errors (e.g. a 401 on login means wrong credentials).
  void handle<T>(
    ApiResult<T> result, {
    required void Function(T data) onSuccess,
    required void Function(AppFailure failure) onFailure,
    Map<ApiErrorType, String Function(AppLocalizations tr)>? messages,
  }) {
    if (isClosed) return;
    switch (result) {
      case ApiSuccess(:final data):
        onSuccess(data);
      case ApiFailure(isCancelled: true):
        break;
      case ApiFailure(:final failure):
        onFailure(
          messages == null
              ? failure
              : ErrorHandler.handle(failure, messages: messages),
        );
    }
  }

  /// A state after close (a request that finished late) is dropped instead
  /// of throwing "Cannot emit new states after calling close".
  @override
  void emit(S state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  @mustCallSuper
  Future<void> close() {
    _token.cancel('closed');
    for (final CancelToken token in _latest.values) {
      token.cancel('closed');
    }
    _latest.clear();
    return super.close();
  }
}

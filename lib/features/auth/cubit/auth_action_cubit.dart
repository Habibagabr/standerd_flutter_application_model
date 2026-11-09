import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cubits/cancel_on_close.dart';
import '../../../core/error/error.dart';
import '../../../core/network/api/api_result.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_action_state.dart';

/// Runs one request of an auth screen and reports it: loading, then the
/// result or a translated error. The screen listens and moves on:
///
/// ```dart
/// context.read<AuthActionCubit<OtpSession>>().run(
///   (cancelToken) => repository.requestPasswordReset(
///     contact,
///     cancelToken: cancelToken,
///   ),
/// );
/// ```
///
/// Leaving the screen closes the cubit and cancels the request.
class AuthActionCubit<T> extends Cubit<AuthActionState<T>> with BasicCubit {
  AuthActionCubit() : super(AuthActionState<T>.idle());

  bool get isLoading => state is ActionLoading<T>;

  Future<void> run(
    Future<ApiResult<T>> Function(CancelToken cancelToken) request, {
    Map<ApiErrorType, String Function(AppLocalizations tr)>? messages,
  }) async {
    if (isLoading) return;
    emit(AuthActionState<T>.loading());
    handle(
      await request(cancelToken),
      messages: messages,
      onSuccess: (data) => emit(AuthActionState<T>.success(data)),
      onFailure: (failure) => emit(AuthActionState<T>.failure(failure.message)),
    );
  }
}

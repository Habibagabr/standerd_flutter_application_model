import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/error.dart';
import '../../../core/network/api/api_result.dart';
import '../../../core/network/api/cancel_scope.dart';
import '../../../l10n/app_localizations.dart';
import '../data/models/auth_contact.dart';
import '../data/models/user_data.dart';
import '../data/repository/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  /// Starts logged in when a user was saved by an earlier login.
  AuthCubit(this._repository)
    : super(switch (_repository.cachedUser) {
        final UserData user => Authenticated(user),
        null => const Unauthenticated(),
      });

  final AuthRepository _repository;

  bool get isLoggedIn => state is Authenticated;

  /// The logged-in user, or null when logged out.
  UserData? get user => switch (state) {
    Authenticated(:final user) => user,
    _ => null,
  };

  /// [identifier] is an email or a phone number.
  Future<void> login({required String identifier, required String password}) =>
      _run(
        () => _repository.login(
          contact: AuthContact.parse(identifier),
          password: password,
          // App-wide cubit: the login outlives any screen.
          cancelToken: CancelScope.app,
        ),
        // On login a 401 means wrong credentials, not an expired session.
        messages: {
          ApiErrorType.unauthorized: (tr) => tr.errorInvalidCredentials,
        },
      );

  /// Logged in by another flow, e.g. a verified sign-up code.
  void loggedIn(UserData user) => emit(Authenticated(user));

  Future<void> logout() async {
    emit(const AuthLoading());
    // Logged out locally even if telling the server fails.
    try {
      await _repository.logout();
    } finally {
      emit(const Unauthenticated());
    }
  }

  /// The server rejected the session and the token strategy could not
  /// renew it (single token, or the refresh failed). Called by the
  /// AuthInterceptor; going to Unauthenticated opens the login screen.
  Future<void> sessionExpired() async {
    // Several requests can fail together: log out once.
    if (state is Unauthenticated) return;
    await _repository.clearSession();
    emit(const Unauthenticated());
  }

  /// Runs a login: loading, then logged in as the returned user,
  /// or a failure.
  Future<void> _run(
    Future<ApiResult<UserData>> Function() request, {
    Map<ApiErrorType, String Function(AppLocalizations tr)>? messages,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    switch (await request()) {
      case ApiSuccess(:final data):
        emit(Authenticated(data));
      case ApiFailure(:final failure):
        // Translated into the app's language from the error type.
        emit(
          AuthFailure(ErrorHandler.handle(failure, messages: messages).message),
        );
    }
  }
}

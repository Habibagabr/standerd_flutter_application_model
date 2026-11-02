import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/error.dart';
import '../../../l10n/app_localizations.dart';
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

  Future<void> login({required String email, required String password}) => _run(
    () => _repository.login(email: email.trim(), password: password),
    // On login a 401 means wrong credentials, not an expired session.
    messages: {ApiErrorType.unauthorized: (tr) => tr.errorInvalidCredentials},
  );

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) => _run(
    () => _repository.signup(
      name: name.trim(),
      email: email.trim(),
      password: password,
    ),
  );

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

  /// Runs a login or signup: loading, then logged in as the returned user,
  /// or a failure.
  Future<void> _run(
    Future<UserData> Function() request, {
    Map<ApiErrorType, String Function(AppLocalizations tr)>? messages,
  }) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      emit(Authenticated(await request()));
    } catch (error) {
      // Translated into the app's language from the Dio error / status code.
      emit(AuthFailure(ErrorHandler.handle(error, messages: messages).message));
    }
  }
}

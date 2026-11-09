import 'package:freezed_annotation/freezed_annotation.dart';

import '../data/models/user_data.dart';

part 'auth_state.freezed.dart';

/// Where the user's session stands. A sealed freezed union: a `switch` must
/// handle every state, and states compare by value
/// (`const AuthFailure('x') == const AuthFailure('x')`).
///
/// After changing this file run:
/// `dart run build_runner build`
@freezed
sealed class AuthState with _$AuthState {
  /// Logged in as [user]; its role decides what the UI shows.
  const factory AuthState.authenticated(UserData user) = Authenticated;

  /// Logged out, or never logged in.
  const factory AuthState.unauthenticated() = Unauthenticated;

  /// A login, signup or logout request is running.
  const factory AuthState.loading() = AuthLoading;

  /// The last login or signup failed; the user is still logged out.
  /// [message] is the server's text, or null to show the generic one.
  const factory AuthState.failure([String? message]) = AuthFailure;
}

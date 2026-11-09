import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_action_state.freezed.dart';

/// One request of an auth screen (send a code, set a new password, …).
///
/// After changing this file run:
/// `dart run build_runner build`
@freezed
sealed class AuthActionState<T> with _$AuthActionState<T> {
  const factory AuthActionState.idle() = ActionIdle<T>;

  const factory AuthActionState.loading() = ActionLoading<T>;

  const factory AuthActionState.success(T data) = ActionSuccess<T>;

  /// [message] is translated, ready to show.
  const factory AuthActionState.failure(String message) = ActionFailure<T>;
}

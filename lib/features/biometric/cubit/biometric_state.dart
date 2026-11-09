import 'package:freezed_annotation/freezed_annotation.dart';

part 'biometric_state.freezed.dart';

/// Something to tell the user once (a pop-up or snack bar).
enum BiometricNotice {
  none,

  /// The phone's fingerprints / faces changed: biometric login was turned
  /// off and the user must log in with the password.
  changed,

  /// The server no longer accepts this phone's biometric token.
  revoked,

  /// No fingerprint / face is set up on the phone.
  notEnrolled,

  /// Too many tries, or another error; [BiometricState.message] may say
  /// more.
  failed,
}

/// After changing this file run: `dart run build_runner build`
@freezed
abstract class BiometricState with _$BiometricState {
  const BiometricState._();

  const factory BiometricState({
    /// On in `config/<env>.json` and the phone has the hardware.
    @Default(false) bool isSupported,

    /// The user turned on biometric login (and the app lock).
    @Default(false) bool isEnabled,

    /// The lock screen covers the app.
    @Default(false) bool isLocked,

    /// A prompt or request is running.
    @Default(false) bool isBusy,
    @Default(BiometricNotice.none) BiometricNotice notice,

    /// Counts notices, so the same one twice is shown twice.
    @Default(0) int noticeCount,
    String? message,
  }) = _BiometricState;

  /// The login screen offers "Log in with biometrics".
  bool get canLogin => isSupported && isEnabled;
}

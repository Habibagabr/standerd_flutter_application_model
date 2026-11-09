import 'package:freezed_annotation/freezed_annotation.dart';

import '../data/models/otp_session.dart';

part 'otp_state.freezed.dart';

enum OtpStatus {
  /// Waiting for the user to type the code.
  idle,
  verifying,

  /// Asking for a new code.
  resending,

  /// The code was right; the screen moves on.
  verified,
}

/// The code screen. After changing this file run:
/// `dart run build_runner build`
@freezed
abstract class OtpState with _$OtpState {
  const OtpState._();

  const factory OtpState({
    required OtpSession session,
    @Default(OtpStatus.idle) OtpStatus status,

    /// Translated; shown under the code boxes.
    String? error,

    /// Until another code can be asked for; 0 = now.
    @Default(0) int secondsLeft,

    /// Each new code clears the boxes.
    @Default(0) int codesSent,

    /// After a verified password-reset code: allows the new password.
    String? resetToken,
  }) = _OtpState;

  bool get canResend => secondsLeft == 0 && status == OtpStatus.idle;
}

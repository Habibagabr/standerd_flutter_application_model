import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cubits/cancel_on_close.dart';
import '../../../core/error/error.dart';
import '../../../l10n/app_localizations.dart';
import '../data/models/otp_channel.dart';
import '../data/models/otp_session.dart';
import '../data/repository/auth_repository.dart';
import 'auth_cubit.dart';
import 'otp_state.dart';

/// Checks the code of an [OtpSession] and sends new ones, with the
/// countdown before the next one is allowed.
///
/// A verified sign-up code logs the user in ([AuthCubit]); a verified
/// password-reset code gives [OtpState.resetToken]. Leaving the screen
/// cancels the request that is running.
class OtpCubit extends Cubit<OtpState> with BasicCubit {
  OtpCubit({
    required OtpSession session,
    required this._repository,
    required this._auth,
  }) : super(OtpState(session: session)) {
    _countDown(session.resendAfter);
  }

  final AuthRepository _repository;
  final AuthCubit _auth;
  Timer? _timer;

  /// A rejected code, not a broken form.
  static final Map<ApiErrorType, String Function(AppLocalizations tr)>
  _codeMessages = {
    ApiErrorType.validation: (tr) => tr.otpInvalid,
    ApiErrorType.badRequest: (tr) => tr.otpInvalid,
  };

  Future<void> verify(String code) async {
    if (state.status != OtpStatus.idle) return;
    emit(state.copyWith(status: OtpStatus.verifying, error: null));
    final OtpSession session = state.session;
    switch (session.purpose) {
      case OtpPurpose.signup:
        handle(
          await _repository.verifySignup(
            session,
            code,
            cancelToken: cancelToken,
          ),
          messages: _codeMessages,
          onSuccess: (user) {
            _done(state.copyWith(status: OtpStatus.verified));
            _auth.loggedIn(user);
          },
          onFailure: _failed,
        );
      case OtpPurpose.resetPassword:
        handle(
          await _repository.verifyPasswordReset(
            session,
            code,
            cancelToken: cancelToken,
          ),
          messages: _codeMessages,
          onSuccess: (token) => _done(
            state.copyWith(status: OtpStatus.verified, resetToken: token),
          ),
          onFailure: _failed,
        );
    }
  }

  /// Sends a new code, by [channel] when given (e.g. WhatsApp instead of
  /// SMS).
  Future<void> resend({OtpChannel? channel}) async {
    if (state.status != OtpStatus.idle) return;
    if (channel == null && !state.canResend) return;
    emit(state.copyWith(status: OtpStatus.resending, error: null));
    handle(
      await _repository.resendOtp(
        state.session,
        channel: channel,
        cancelToken: cancelToken,
      ),
      onSuccess: (session) {
        emit(
          state.copyWith(
            session: session,
            status: OtpStatus.idle,
            codesSent: state.codesSent + 1,
          ),
        );
        _countDown(session.resendAfter);
      },
      onFailure: _failed,
    );
  }

  void _failed(AppFailure failure) =>
      emit(state.copyWith(status: OtpStatus.idle, error: failure.message));

  /// Hides the error once the user types again.
  void clearError() {
    if (state.error != null) emit(state.copyWith(error: null));
  }

  void _countDown(Duration wait) {
    _timer?.cancel();
    emit(state.copyWith(secondsLeft: wait.inSeconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final int left = state.secondsLeft - 1;
      if (left <= 0) timer.cancel();
      emit(state.copyWith(secondsLeft: left < 0 ? 0 : left));
    });
  }

  void _done(OtpState verified) {
    _timer?.cancel();
    if (!isClosed) emit(verified.copyWith(secondsLeft: 0));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

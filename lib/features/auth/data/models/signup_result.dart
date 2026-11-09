import 'otp_session.dart';
import 'user_data.dart';

/// What happens after "Create account", decided by `signupVerification`
/// in the env (and, once the API exists, by its answer).
///
/// To add email verification later: add e.g. `SignupNeedsEmailLink` here
/// and `SignupVerification.emailLink` in the config; the compiler then
/// points at the sign-up screen's `switch`, where its screen goes.
sealed class SignupResult {
  const SignupResult();
}

/// The account exists and the user is logged in (no checks).
final class SignupComplete extends SignupResult {
  const SignupComplete(this.user);

  final UserData user;
}

/// A code was sent; the account is confirmed on the code screen.
final class SignupNeedsOtp extends SignupResult {
  const SignupNeedsOtp(this.session);

  final OtpSession session;
}

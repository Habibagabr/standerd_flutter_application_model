import '../../../../core/config/auth_config.dart';
import 'auth_contact.dart';
import 'otp_channel.dart';

/// The env's [AuthConfig] for the auth screens: which screens exist, and
/// the OTP channels as real [OtpChannel]s.
///
/// Built once at start-up: an unknown channel id in `otpChannels` stops the
/// app there, naming the key.
class AuthOptions {
  AuthOptions(this.config)
    : channels = [
        for (final String id in config.otpChannels)
          OtpChannel.tryFromId(id) ??
              (throw ArgumentError.value(
                id,
                'otpChannels',
                'must be among '
                    '${OtpChannel.all.map((c) => c.id).join(', ')}',
              )),
      ];

  final AuthConfig config;

  /// The channels the env turned on, best first.
  final List<OtpChannel> channels;

  bool get signupEnabled => config.signupEnabled;

  bool get forgotPasswordEnabled => config.forgotPasswordEnabled;

  bool get signupNeedsOtp =>
      config.signupVerification == SignupVerification.otp;

  bool get resetByOtp =>
      config.forgotPasswordMethod == ForgotPasswordMethod.otp;

  /// The turned-on channels that can reach [contact], best first.
  List<OtpChannel> channelsFor(AuthContact contact) =>
      channels.where((c) => c.canSendTo(contact)).toList();

  bool canSendCodeTo(AuthContact contact) => channelsFor(contact).isNotEmpty;

  /// Sign up by phone: always without a code check; with one, only when a
  /// channel can reach phones.
  bool get signupByPhone => !signupNeedsOtp || _reaches(ContactKind.phone);

  bool get signupByEmail => !signupNeedsOtp || _reaches(ContactKind.email);

  bool _reaches(ContactKind kind) => channels.any((c) => c.reaches == kind);

  /// Fill the code from the SMS (Android).
  bool readsSms(OtpChannel channel) =>
      channel.isSms && config.smsAutofill != SmsAutofill.off;
}

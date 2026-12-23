import 'package:flutter/foundation.dart';

/// How a new account is confirmed after sign up.
///
/// To add a way later (e.g. a link sent by email): add a value here, then
/// the compiler points at every `switch` that must handle it (the sign-up
/// result in `AuthRepository.signup` and the sign-up screen).
enum SignupVerification {
  /// The account is created and logged in at once, no checks.
  none,

  /// A one-time code is sent through one of the [AuthConfig.otpChannels].
  otp,
}

/// How a forgotten password is reset.
enum ForgotPasswordMethod {
  /// A code (OTP), then a new password in the app.
  otp,

  /// The server sends a reset link; the password is changed outside the
  /// app.
  link,
}

/// How the SMS code is filled in on Android.
enum SmsAutofill {
  /// Android asks "Allow the app to read this message?"; any SMS text.
  userConsent,

  /// No question, but the SMS must end with the app's hash.
  retriever,

  /// The user types the code.
  off,
}

/// The auth part of `config/<env>.json`: which screens and options the app
/// has.
@immutable
class AuthConfig {
  const AuthConfig({
    this.signupEnabled = false,
    this.signupVerification = SignupVerification.otp,
    this.forgotPasswordEnabled = true,
    this.forgotPasswordMethod = ForgotPasswordMethod.otp,
    this.otpChannels = const ['sms', 'whatsapp', 'email'],
    this.smsAutofill = SmsAutofill.userConsent,
  });

  /// Login only: sign-up stays off unless an env turns it on. A run
  /// without `--dart-define-from-file` (or a missing key) must not open
  /// account creation by mistake.
  static const AuthConfig defaults = AuthConfig();

  factory AuthConfig.fromEnvironment() => AuthConfig.fromValues(
    signupEnabled: const bool.fromEnvironment(
      'signupEnabled',
      defaultValue: false,
    ),
    signupVerification: const String.fromEnvironment(
      'signupVerification',
      defaultValue: 'otp',
    ),
    forgotPasswordEnabled: const bool.fromEnvironment(
      'forgotPasswordEnabled',
      defaultValue: true,
    ),
    forgotPasswordMethod: const String.fromEnvironment(
      'forgotPasswordMethod',
      defaultValue: 'otp',
    ),
    otpChannels: const String.fromEnvironment(
      'otpChannels',
      defaultValue: 'sms,whatsapp,email',
    ),
    smsAutofill: const String.fromEnvironment(
      'otpSmsAutofill',
      defaultValue: 'userConsent',
    ),
  );

  factory AuthConfig.fromJson(Map<String, dynamic> json) =>
      AuthConfig.fromValues(
        signupEnabled: json['signupEnabled'] as bool? ?? false,
        signupVerification: json['signupVerification'] as String? ?? 'otp',
        forgotPasswordEnabled: json['forgotPasswordEnabled'] as bool? ?? true,
        forgotPasswordMethod: json['forgotPasswordMethod'] as String? ?? 'otp',
        otpChannels: json['otpChannels'] as String? ?? 'sms,whatsapp,email',
        smsAutofill: json['otpSmsAutofill'] as String? ?? 'userConsent',
      );

  /// From the raw JSON values. A wrong value fails at launch and names the
  /// key; so does an OTP flow with no channel to send codes through.
  factory AuthConfig.fromValues({
    required bool signupEnabled,
    required String signupVerification,
    required bool forgotPasswordEnabled,
    required String forgotPasswordMethod,
    required String otpChannels,
    required String smsAutofill,
  }) {
    final AuthConfig config = AuthConfig(
      signupEnabled: signupEnabled,
      signupVerification: _parse(
        SignupVerification.values,
        'signupVerification',
        signupVerification,
      ),
      forgotPasswordEnabled: forgotPasswordEnabled,
      forgotPasswordMethod: _parse(
        ForgotPasswordMethod.values,
        'forgotPasswordMethod',
        forgotPasswordMethod,
      ),
      otpChannels: [
        for (final String id in otpChannels.split(','))
          if (id.trim().isNotEmpty) id.trim(),
      ],
      smsAutofill: _parse(SmsAutofill.values, 'otpSmsAutofill', smsAutofill),
    );
    if (config.usesOtp && config.otpChannels.isEmpty) {
      throw ArgumentError.value(
        otpChannels,
        'otpChannels',
        'is empty, but signupVerification or forgotPasswordMethod is "otp"',
      );
    }
    return config;
  }

  /// "Create account" exists; false = login only.
  final bool signupEnabled;
  final SignupVerification signupVerification;

  /// "Forgot password?" exists.
  final bool forgotPasswordEnabled;
  final ForgotPasswordMethod forgotPasswordMethod;

  /// The ids of the ways codes are sent, best first (e.g. sms, whatsapp,
  /// email). The first one a contact can use is the default; the others
  /// are offered as "send by … instead".
  final List<String> otpChannels;
  final SmsAutofill smsAutofill;

  /// Some flow sends one-time codes.
  bool get usesOtp =>
      (signupEnabled && signupVerification == SignupVerification.otp) ||
      (forgotPasswordEnabled &&
          forgotPasswordMethod == ForgotPasswordMethod.otp);

  static T _parse<T extends Enum>(List<T> values, String key, String value) {
    for (final T option in values) {
      if (option.name == value) return option;
    }
    throw ArgumentError.value(
      value,
      key,
      'must be one of ${values.map((option) => option.name).join(', ')}',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuthConfig &&
      other.signupEnabled == signupEnabled &&
      other.signupVerification == signupVerification &&
      other.forgotPasswordEnabled == forgotPasswordEnabled &&
      other.forgotPasswordMethod == forgotPasswordMethod &&
      listEquals(other.otpChannels, otpChannels) &&
      other.smsAutofill == smsAutofill;

  @override
  int get hashCode => Object.hash(
    signupEnabled,
    signupVerification,
    forgotPasswordEnabled,
    forgotPasswordMethod,
    Object.hashAll(otpChannels),
    smsAutofill,
  );

  @override
  String toString() =>
      'AuthConfig(signup: ${signupEnabled ? signupVerification.name : 'off'}, '
      'forgotPassword: '
      '${forgotPasswordEnabled ? forgotPasswordMethod.name : 'off'}, '
      'otp: ${otpChannels.join('/')}, smsAutofill: ${smsAutofill.name})';
}

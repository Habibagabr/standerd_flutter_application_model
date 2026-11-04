import 'auth_contact.dart';

/// How a one-time code is delivered.
///
/// To add a way (e.g. a voice call):
/// 1. Add a `final class` here and list it in [all].
/// 2. The compiler then points at every `switch` that must handle it
///    (its icon and text in `otp_channel_view.dart`).
/// 3. Put its [id] in `otpChannels` of the `config/<env>.json` files that
///    use it.
///
/// Which channels an app uses, and in what order, comes from the env
/// (`AuthOptions.channels`); [id] is the name there and in the API.
sealed class OtpChannel {
  const OtpChannel();

  /// Every channel the app knows. The env picks from these.
  static const List<OtpChannel> all = [SmsOtp(), WhatsAppOtp(), EmailOtp()];

  /// The channel named [id], or null when the app has none by that name.
  static OtpChannel? tryFromId(String id) {
    for (final OtpChannel channel in all) {
      if (channel.id == id) return channel;
    }
    return null;
  }

  String get id;

  /// The code arrives as an SMS the app can read (Android autofill).
  bool get isSms => false;

  /// The kind of contact it sends to.
  ContactKind get reaches;

  bool canSendTo(AuthContact contact) => contact.kind == reaches;
}

final class SmsOtp extends OtpChannel {
  const SmsOtp();

  @override
  String get id => 'sms';

  @override
  bool get isSms => true;

  @override
  ContactKind get reaches => ContactKind.phone;
}

final class WhatsAppOtp extends OtpChannel {
  const WhatsAppOtp();

  @override
  String get id => 'whatsapp';

  @override
  ContactKind get reaches => ContactKind.phone;
}

final class EmailOtp extends OtpChannel {
  const EmailOtp();

  @override
  String get id => 'email';

  @override
  ContactKind get reaches => ContactKind.email;
}

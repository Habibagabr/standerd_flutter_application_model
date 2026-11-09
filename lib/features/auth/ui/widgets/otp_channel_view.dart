import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/auth_contact.dart';
import '../../data/models/otp_channel.dart';

/// How each [OtpChannel] looks. `OtpChannel` is sealed: a new channel does
/// not compile until it is added to these switches.
extension OtpChannelView on OtpChannel {
  IconData get icon => switch (this) {
    SmsOtp() => Icons.sms_outlined,
    WhatsAppOtp() => Icons.chat_outlined,
    EmailOtp() => Icons.email_outlined,
  };

  String label(AppLocalizations tr) => switch (this) {
    SmsOtp() => tr.otpChannelSms,
    WhatsAppOtp() => tr.otpChannelWhatsApp,
    EmailOtp() => tr.otpChannelEmail,
  };

  /// "We sent a 6-digit code by SMS to" (the contact follows).
  String sentTo(AppLocalizations tr, int length) => switch (this) {
    SmsOtp() => tr.otpSentSms(length),
    WhatsAppOtp() => tr.otpSentWhatsApp(length),
    EmailOtp() => tr.otpSentEmail(length),
  };
}

extension AuthContactView on AuthContact {
  IconData get icon => switch (this) {
    EmailContact() => Icons.email_outlined,
    PhoneContact() => Icons.phone_iphone_rounded,
  };
}

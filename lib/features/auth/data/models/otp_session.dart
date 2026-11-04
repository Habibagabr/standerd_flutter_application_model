import 'package:flutter/foundation.dart';

import 'auth_contact.dart';
import 'otp_channel.dart';

/// Why a code was sent; decides what verifying it does.
enum OtpPurpose {
  /// Confirms a new account; verifying logs the user in.
  signup,

  /// Proves who forgot the password; verifying allows a new password.
  resetPassword,
}

/// A code the server sent and waits for.
@immutable
class OtpSession {
  const OtpSession({
    required this.id,
    required this.purpose,
    required this.contact,
    required this.channel,
    this.codeLength = 6,
    this.resendAfter = const Duration(seconds: 60),
  });

  /// The server's id for this request, sent back with the code.
  final String id;
  final OtpPurpose purpose;

  /// Where the code went.
  final AuthContact contact;
  final OtpChannel channel;
  final int codeLength;

  /// How long before another code can be asked for.
  final Duration resendAfter;

  OtpSession copyWith({
    String? id,
    OtpChannel? channel,
    Duration? resendAfter,
  }) => OtpSession(
    id: id ?? this.id,
    purpose: purpose,
    contact: contact,
    channel: channel ?? this.channel,
    codeLength: codeLength,
    resendAfter: resendAfter ?? this.resendAfter,
  );

  @override
  String toString() =>
      'OtpSession(${purpose.name}, ${channel.id} to ${contact.masked})';
}

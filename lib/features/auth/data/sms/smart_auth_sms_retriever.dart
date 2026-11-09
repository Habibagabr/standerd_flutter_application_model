import 'package:pinput/pinput.dart';
import 'package:smart_auth/smart_auth.dart';

/// Fills the code boxes from the SMS on Android, without any SMS
/// permission:
///
/// - [SmsAutofillMode.userConsent] (default): Android shows "Allow the app
///   to read this message?" for the code SMS; works with any SMS text.
/// - [SmsAutofillMode.retriever]: fully automatic, but the server must end
///   the SMS with the app's hash (`SmartAuth.instance.getAppSignature()`,
///   different for debug and release builds).
///
/// iOS needs nothing: the keyboard suggests the code from Messages.
class SmartAuthSmsRetriever implements SmsRetriever {
  SmartAuthSmsRetriever({
    this.mode = SmsAutofillMode.userConsent,
    this.senderPhoneNumber,
  });

  final SmsAutofillMode mode;

  /// Only SMS from this number, for the consent mode (optional).
  final String? senderPhoneNumber;

  SmartAuth get _auth => SmartAuth.instance;

  @override
  bool get listenForMultipleSms => false;

  @override
  Future<String?> getSmsCode() async {
    final SmartAuthResult<SmartAuthSms> result = switch (mode) {
      SmsAutofillMode.userConsent => await _auth.getSmsWithUserConsentApi(
        senderPhoneNumber: senderPhoneNumber,
      ),
      SmsAutofillMode.retriever => await _auth.getSmsWithRetrieverApi(),
    };
    return result.data?.code;
  }

  @override
  Future<void> dispose() async {
    await switch (mode) {
      SmsAutofillMode.userConsent => _auth.removeUserConsentApiListener(),
      SmsAutofillMode.retriever => _auth.removeSmsRetrieverApiListener(),
    };
  }
}

enum SmsAutofillMode { userConsent, retriever }

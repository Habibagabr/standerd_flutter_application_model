import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/theme/theme.dart';

/// One box per digit of the code, in the app's colors. With [readSms] the
/// code is filled in from the SMS on Android (see SmartAuthSmsRetriever);
/// the keyboard also offers it on iOS and on Android with Google autofill.
class OtpCodeField extends StatelessWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    required this.length,
    required this.onCompleted,
    this.onChanged,
    this.readSms = false,
    this.hasError = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final int length;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final bool readSms;
  final bool hasError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final PinTheme base = PinTheme(
      width: 48,
      height: 56,
      textStyle: AppTextStyles.headlineMedium(color: colors.textOnBackground),
      decoration: BoxDecoration(
        color: colors.inputFillColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.borderColor),
      ),
    );
    Border border(Color color) => Border.all(color: color, width: 2);

    // Codes are digits left to right, also in Arabic.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Pinput(
        controller: controller,
        length: length,
        autofocus: true,
        enabled: enabled,
        forceErrorState: hasError,
        keyboardType: TextInputType.number,
        smsRetriever: readSms && defaultTargetPlatform == TargetPlatform.android
            ? getIt<SmsRetriever>()
            : null,
        hapticFeedbackType: HapticFeedbackType.lightImpact,
        separatorBuilder: (_) => AppGaps.horizontalSm,
        defaultPinTheme: base,
        focusedPinTheme: base.copyBorderWith(
          border: border(colors.buttonColor),
        ),
        submittedPinTheme: base.copyBorderWith(
          border: Border.all(color: colors.textSecondary),
        ),
        errorPinTheme: base.copyBorderWith(border: border(colors.error)),
        onChanged: onChanged,
        onCompleted: onCompleted,
      ),
    );
  }
}

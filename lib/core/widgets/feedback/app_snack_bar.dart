import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../../extensions/app_themes_extension.dart';
import '../../extensions/localization_extension.dart';
import '../../theme/theme.dart';

/// Snack bars in the app's colors, laid out right-to-left in Arabic:
/// `context.showSuccessSnackBar('Saved')`, `context.showErrorSnackBar('...')`.
///
/// Needs `ToastificationWrapper` around `MaterialApp` (set up in main.dart).
extension AppSnackBarExtension on BuildContext {
  void showSuccessSnackBar(String message, {String? title}) => _show(
    type: ToastificationType.success,
    color: appColors.success,
    icon: Icons.check_circle_rounded,
    title: title ?? tr.success,
    message: message,
  );

  void showErrorSnackBar(String message, {String? title}) => _show(
    type: ToastificationType.error,
    color: appColors.error,
    icon: Icons.error_rounded,
    title: title ?? tr.error,
    message: message,
  );

  void showWarningSnackBar(String message, {String? title}) => _show(
    type: ToastificationType.warning,
    color: appColors.warning,
    icon: Icons.warning_rounded,
    title: title ?? tr.warning,
    message: message,
  );

  void showInfoSnackBar(String message, {String? title}) => _show(
    type: ToastificationType.info,
    color: appColors.info,
    icon: Icons.info_rounded,
    title: title ?? tr.info,
    message: message,
  );

  void _show({
    required ToastificationType type,
    required Color color,
    required IconData icon,
    required String title,
    required String message,
  }) {
    final AppThemeColors colors = appColors;

    toastification.show(
      context: this,
      type: type,
      style: ToastificationStyle.flatColored,
      // Follows the app language: right-to-left in Arabic.
      direction: Directionality.of(this),
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 4),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium(
          color: colors.textOnCard,
          weight: AppFontWeights.semiBold,
        ),
      ),
      description: Text(
        message,
        style: AppTextStyles.bodySmall(color: colors.textSecondary),
      ),
      icon: Icon(icon, color: color),
      primaryColor: color,
      backgroundColor: colors.cardColor,
      foregroundColor: colors.textOnCard,
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color.withValues(alpha: 0.4)),
      margin: padding(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      showProgressBar: false,
      closeOnClick: true,
      dragToClose: true,
      closeButton: ToastCloseButton(
        showType: CloseButtonShowType.always,
        buttonBuilder: (context, onClose) => IconButton(
          onPressed: onClose,
          tooltip: context.tr.close,
          icon: Icon(Icons.close_rounded, color: colors.textSecondary),
        ),
      ),
    );
  }
}

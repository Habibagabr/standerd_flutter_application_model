import 'dart:async';

import 'package:flutter/material.dart';

import '../../extensions/app_themes_extension.dart';
import '../../extensions/localization_extension.dart';
import '../../theme/theme.dart';

/// Opens a pop-up in the app's style with your [body] and OK / Cancel buttons.
///
/// Returns true when the user presses OK, false on Cancel, a tap outside,
/// or the back button.
///
/// [onOk] runs when OK is pressed; while it runs (e.g. an API call) the OK
/// button shows a spinner and the pop-up stays open, then closes with true.
/// If [onOk] throws, the pop-up stays open so the user can try again.
///
/// ```dart
/// final bool confirmed = await showAppDialog(
///   context: context,
///   title: 'Delete item?',
///   body: const Text('This cannot be undone.'),
///   isDestructive: true,
/// );
/// ```
Future<bool> showAppDialog({
  required BuildContext context,
  required Widget body,
  String? title,
  IconData? icon,
  String? okText,
  String? cancelText,
  FutureOr<void> Function()? onOk,
  bool showCancel = true,
  bool isDestructive = false,
  bool barrierDismissible = true,
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => AppDialog(
      title: title,
      icon: icon,
      body: body,
      okText: okText,
      cancelText: cancelText,
      onOk: onOk,
      showCancel: showCancel,
      isDestructive: isDestructive,
    ),
  );
  return result ?? false;
}

/// The pop-up shown by [showAppDialog]. Use the function rather than this
/// widget directly.
class AppDialog extends StatefulWidget {
  const AppDialog({
    super.key,
    required this.body,
    this.title,
    this.icon,
    this.okText,
    this.cancelText,
    this.onOk,
    this.showCancel = true,
    this.isDestructive = false,
  });

  final Widget body;
  final String? title;
  final IconData? icon;
  final String? okText;
  final String? cancelText;
  final FutureOr<void> Function()? onOk;
  final bool showCancel;

  /// Paints the OK button in the error color, for delete / logout and such.
  final bool isDestructive;

  @override
  State<AppDialog> createState() => _AppDialogState();
}

class _AppDialogState extends State<AppDialog> {
  bool _busy = false;

  Future<void> _onOk() async {
    if (widget.onOk != null) {
      setState(() => _busy = true);
      try {
        await widget.onOk!();
      } catch (_) {
        if (mounted) setState(() => _busy = false);
        return;
      }
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final Color okColor = widget.isDestructive
        ? colors.error
        : colors.buttonColor;

    return PopScope(
      // Keeps the pop-up open while OK's work is running.
      canPop: !_busy,
      child: Dialog(
        backgroundColor: colors.dialogColor,
        surfaceTintColor: AppPalette.transparent,
        insetPadding: padding(all: AppSpacing.lg),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: padding(all: AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.icon != null) ...[
                  Center(
                    child: Container(
                      padding: padding(all: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: okColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(widget.icon, size: 32, color: okColor),
                    ),
                  ),
                  AppGaps.verticalMd,
                ],
                if (widget.title != null) ...[
                  Text(
                    widget.title!,
                    textAlign: widget.icon != null
                        ? TextAlign.center
                        : TextAlign.start,
                    style: AppTextStyles.headlineSmall(
                      color: colors.textOnCard,
                    ),
                  ),
                  AppGaps.verticalMd,
                ],
                // A long body scrolls instead of pushing the buttons away.
                Flexible(
                  child: SingleChildScrollView(
                    child: DefaultTextStyle.merge(
                      style: AppTextStyles.bodyMedium(
                        color: colors.textSecondary,
                      ),
                      child: widget.body,
                    ),
                  ),
                ),
                AppGaps.verticalLg,
                Row(
                  children: [
                    if (widget.showCancel) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _busy
                              ? null
                              : () => Navigator.of(context).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.textOnCard,
                            side: BorderSide(color: colors.borderColor),
                            minimumSize: const Size.fromHeight(
                              AppSizes.buttonHeight,
                            ),
                          ),
                          child: Text(widget.cancelText ?? context.tr.cancel),
                        ),
                      ),
                      AppGaps.horizontalSm,
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _busy ? null : _onOk,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: okColor,
                          disabledBackgroundColor: okColor.withValues(
                            alpha: 0.6,
                          ),
                          minimumSize: const Size.fromHeight(
                            AppSizes.buttonHeight,
                          ),
                        ),
                        child: _busy
                            ? SizedBox.square(
                                dimension: AppSizes.iconMd - 4,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: colors.textOnButton,
                                ),
                              )
                            : Text(widget.okText ?? context.tr.ok),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

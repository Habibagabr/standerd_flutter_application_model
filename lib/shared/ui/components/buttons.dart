import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';

/// The looks a button can have in the field app.
enum AppButtonVariant {
  /// Red, filled: the main action ("التالي", "تم التسليم").
  primary,

  /// White with a dark outline: the other action ("السابق", "إلغاء").
  secondary,

  /// Soft red outline: "تسجيل الخروج".
  dangerOutline,

  /// Dashed outline: "+ إضافة سطر".
  dashed,

  /// Small grey pill: "تحديث", "حذف", "مسح".
  subtle,
}

/// One button for every action in the app, picked by [variant].
///
/// ```dart
/// AppButton(label: 'التالي', onPressed: next)
/// AppButton(label: 'السابق', variant: AppButtonVariant.secondary, onPressed: back)
/// AppButton(label: 'إضافة سطر', icon: Icons.add, variant: AppButtonVariant.dashed, onPressed: add)
/// AppButton(label: 'تحديث', variant: AppButtonVariant.subtle, onPressed: refresh)
/// ```
///
/// [isLoading] shows a spinner and blocks taps: the screen's cubit decides
/// when, the button only shows it.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expanded = true,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  /// Takes the full width (ignored by [AppButtonVariant.subtle]).
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final bool subtle = variant == AppButtonVariant.subtle;
    final VoidCallback? tap = isLoading ? null : onPressed;

    final Color foreground = switch (variant) {
      AppButtonVariant.primary => colors.textOnButton,
      AppButtonVariant.dangerOutline => colors.buttonColor,
      _ => colors.textOnCard,
    };

    final Widget content = isLoading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: foreground,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: subtle ? 16 : 20),
                AppGaps.horizontalSm,
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final TextStyle textStyle = subtle
        ? AppTextStyles.bodySmall(weight: AppFontWeights.semiBold)
        : AppTextStyles.bodyLarge(weight: AppFontWeights.bold);
    final Size minimumSize = subtle
        ? const Size(0, 36)
        : Size(expanded ? double.infinity : 0, AppSizes.buttonHeight + 4);
    final OutlinedBorder shape = subtle
        ? const StadiumBorder()
        : RoundedRectangleBorder(borderRadius: AppRadius.card);

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: tap,
        style: FilledButton.styleFrom(
          minimumSize: minimumSize,
          shape: shape,
          textStyle: textStyle,
        ),
        child: content,
      ),
      AppButtonVariant.dashed => _DashedBorder(
        color: colors.textOnCard,
        radius: AppRadius.lg,
        child: TextButton(
          onPressed: tap,
          style: TextButton.styleFrom(
            foregroundColor: foreground,
            minimumSize: minimumSize,
            shape: shape,
            textStyle: textStyle,
          ),
          child: content,
        ),
      ),
      _ => OutlinedButton(
        onPressed: tap,
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          backgroundColor: variant == AppButtonVariant.subtle
              ? colors.cardColor
              : null,
          side: BorderSide(
            color: switch (variant) {
              AppButtonVariant.dangerOutline => colors.buttonColor.withValues(
                alpha: 0.35,
              ),
              AppButtonVariant.subtle => colors.dividerColor,
              _ => colors.textOnCard,
            },
            width: subtle ? AppSizes.borderThin : AppSizes.borderThick,
          ),
          minimumSize: minimumSize,
          padding: subtle ? padding(horizontal: AppSpacing.md) : null,
          shape: shape,
          textStyle: textStyle,
        ),
        child: content,
      ),
    };
    return button;
  }
}

/// The bar at the bottom of a form screen: the other action (outlined) and
/// the main action (red), side by side, or the main one alone.
///
/// ```dart
/// BottomActionBar(
///   primaryLabel: 'التالي',  onPrimary: next,
///   secondaryLabel: 'السابق', onSecondary: back,
/// )
/// ```
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.isPrimaryLoading = false,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool isPrimaryLoading;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.cardColor,
        border: Border(top: BorderSide(color: colors.dividerColor)),
      ),
      child: SafeArea(
        top: false,
        minimum: padding(all: AppSpacing.md),
        child: Row(
          // A Row follows the text direction: the first child is on the
          // right in Arabic. The secondary action comes first, so the main
          // (red) action ends up on the end side, as in the design, in both
          // languages.
          children: [
            if (secondaryLabel != null) ...[
              Expanded(
                child: AppButton(
                  label: secondaryLabel!,
                  onPressed: isPrimaryLoading ? null : onSecondary,
                  variant: AppButtonVariant.secondary,
                ),
              ),
              AppGaps.horizontalSm,
            ],
            Expanded(
              child: AppButton(
                label: primaryLabel,
                onPressed: onPrimary,
                isLoading: isPrimaryLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws a dashed rounded outline around [child] (the "+ إضافة سطر" button,
/// the capture tile, the signature box). Flutter has no dashed border, so it
/// is painted by hand.
class _DashedBorder extends StatelessWidget {
  const _DashedBorder({
    required this.child,
    required this.color,
    required this.radius,
  });

  final Widget child;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: DashedBorderPainter(color: color, radius: radius),
    child: child,
  );
}

/// Paints a dashed rounded rectangle on the edge of its widget. Public so
/// other components (photo capture, signature) can use it.
class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({
    required this.color,
    this.radius = AppRadius.md,
    this.strokeWidth = 1.5,
    this.dash = 6,
    this.gap = 4,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final RRect rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(strokeWidth / 2);

    // Walk along the outline and draw every other piece.
    for (final metric in (Path()..addRRect(rect)).computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap;
}

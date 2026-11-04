import 'package:flutter/material.dart';

import '../../extensions/app_themes_extension.dart';
import '../../theme/colors/app_theme_colors.dart';
import '../../theme/dimens/app_radius.dart';
import '../../theme/dimens/app_spacing.dart';
import '../../theme/text/app_font_weights.dart';
import '../../theme/text/app_text_styles.dart';

/// The color of a badge, from the theme.
enum AppBadgeTone { brand, success, warning, error, info, neutral }

/// A small label: "New", "Sale", "Paid", or a dot.
///
/// ```dart
/// const AppBadge('New')
/// AppBadge(context.tr.paid, tone: AppBadgeTone.success)
/// const AppBadge.dot()                         // an unread dot
/// AppBadge.count(5)                            // 5, 99+ past [max]
/// AppBadge.on(child: Icon(Icons.notifications), badge: AppBadge.count(3))
/// ```
class AppBadge extends StatelessWidget {
  const AppBadge(
    String this._text, {
    super.key,
    this.tone = AppBadgeTone.brand,
    this.icon,
    this.outlined = false,
  }) : _count = null,
       max = 99;

  /// A dot without text.
  const AppBadge.dot({super.key, this.tone = AppBadgeTone.brand})
    : _text = null,
      _count = null,
      max = 99,
      icon = null,
      outlined = false;

  /// A number, shown as `99+` past [max]. Nothing at all for 0.
  const AppBadge.count(
    int count, {
    super.key,
    this.max = 99,
    this.tone = AppBadgeTone.error,
  }) : _count = count,
       _text = null,
       icon = null,
       outlined = false;

  final String? _text;
  final int? _count;

  /// Counts above it show as `max+`.
  final int max;
  final AppBadgeTone tone;
  final IconData? icon;

  /// Tone-colored text and border on a clear background.
  final bool outlined;

  /// The text shown; null for a dot.
  String? get label => switch (_count) {
    null => _text,
    final int c => c > max ? '$max+' : '$c',
  };

  bool get _hideWhenEmpty => _count != null && _count <= 0;

  static const double dotSize = 8;

  /// Places [badge] on the top end corner of [child] (an icon, an avatar).
  static Widget on({Key? key, required Widget child, required Widget badge}) =>
      Stack(
        key: key,
        clipBehavior: Clip.none,
        children: [
          child,
          PositionedDirectional(top: -4, end: -4, child: badge),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (_hideWhenEmpty) return const SizedBox.shrink();
    final (Color background, Color foreground) = _colors(context.appColors);

    if (label == null) {
      return Container(
        width: dotSize,
        height: dotSize,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      );
    }

    final Color textColor = outlined ? background : foreground;
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: outlined ? null : background,
        border: outlined ? Border.all(color: background) : null,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label!,
            maxLines: 1,
            style: AppTextStyles.bodySmall(
              color: textColor,
              weight: AppFontWeights.semiBold,
              height: 1.2,
            ).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }

  (Color, Color) _colors(AppThemeColors c) => switch (tone) {
    AppBadgeTone.brand => (c.buttonColor, c.textOnButton),
    AppBadgeTone.success => (c.success, Colors.white),
    AppBadgeTone.warning => (c.warning, Colors.white),
    AppBadgeTone.error => (c.error, Colors.white),
    AppBadgeTone.info => (c.info, Colors.white),
    AppBadgeTone.neutral => (c.chipColor, c.textOnChip),
  };
}

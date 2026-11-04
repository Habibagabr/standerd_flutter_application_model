import 'package:flutter/material.dart';

import '../../extensions/app_themes_extension.dart';
import '../../theme/dimens/app_sizes.dart';
import '../../theme/dimens/app_spacing.dart';
import '../../theme/text/app_text_styles.dart';

/// A thin line in the theme's divider color, across or up and down, with
/// optional text in the middle.
///
/// ```dart
/// const AppDivider()                          // between sections
/// AppDivider(label: context.tr.or)            // ──── or ────
/// const AppDivider(indent: AppSpacing.md)     // inset in a list
/// const AppDivider.vertical(height: 24)       // in a Row: A | B
/// ```
class AppDivider extends StatelessWidget {
  const AppDivider({
    super.key,
    this.label,
    this.space = AppSpacing.md,
    this.indent = 0,
    this.color,
  }) : _vertical = false,
       height = null;

  /// A vertical line; give it a [height] when its Row has no fixed height.
  const AppDivider.vertical({
    super.key,
    this.space = AppSpacing.md,
    this.height,
    this.color,
  }) : _vertical = true,
       label = null,
       indent = 0;

  /// Text in the middle of the line.
  final String? label;

  /// The room the divider takes across its line (the line is centered).
  final double space;

  /// Empty space at both ends of the line.
  final double indent;

  final double? height;
  final Color? color;
  final bool _vertical;

  @override
  Widget build(BuildContext context) {
    final Color lineColor = color ?? context.appColors.dividerColor;

    if (_vertical) {
      final Widget line = VerticalDivider(
        width: space,
        thickness: AppSizes.divider,
        color: lineColor,
      );
      return height == null ? line : SizedBox(height: height, child: line);
    }

    Widget line() =>
        Divider(height: space, thickness: AppSizes.divider, color: lineColor);

    if (label == null) {
      return Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: indent),
        child: line(),
      );
    }
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: indent),
      child: Row(
        children: [
          Expanded(child: line()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              label!,
              style: AppTextStyles.bodySmall(
                color: context.appColors.textSecondary,
              ),
            ),
          ),
          Expanded(child: line()),
        ],
      ),
    );
  }
}

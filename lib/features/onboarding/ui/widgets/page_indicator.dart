import 'package:flutter/material.dart';

import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/theme/theme.dart';

/// Row of dots; the current page's dot stretches into a pill.
class PageIndicator extends StatelessWidget {
  const PageIndicator({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: padding(horizontal: AppSpacing.xs),
            width: i == current ? AppSpacing.lg : AppSpacing.sm,
            height: AppSpacing.sm,
            decoration: BoxDecoration(
              color: i == current ? colors.buttonColor : colors.dividerColor,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
      ],
    );
  }
}

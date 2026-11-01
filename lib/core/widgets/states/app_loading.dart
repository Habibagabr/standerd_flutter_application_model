import 'package:flutter/material.dart';

import '../../extensions/app_themes_extension.dart';
import '../../theme/theme.dart';

/// Centered spinner in the app's colors, with an optional line under it.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message, this.size = 40});

  final String? message;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              strokeCap: StrokeCap.round,
              color: colors.progressColor,
              backgroundColor: colors.progressColor.withValues(alpha: 0.15),
            ),
          ),
          if (message != null) ...[
            AppGaps.verticalMd,
            Text(
              message!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// Covers [child] with a dimmed layer and a spinner while [isLoading], and
/// blocks taps under it: for submitting a form or saving.
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  final bool isLoading;
  final Widget child;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: context.appColors.background.withValues(alpha: 0.7),
              child: AbsorbPointer(child: AppLoading(message: message)),
            ),
          ),
      ],
    );
  }
}

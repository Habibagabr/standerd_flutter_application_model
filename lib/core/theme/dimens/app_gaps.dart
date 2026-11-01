import 'package:flutter/material.dart';

import 'app_spacing.dart';

abstract final class AppGaps {
  // Vertical gaps (height), for Columns
  static const SizedBox verticalXs = SizedBox(height: AppSpacing.xs);
  static const SizedBox verticalSm = SizedBox(height: AppSpacing.sm);
  static const SizedBox verticalMd = SizedBox(height: AppSpacing.md);
  static const SizedBox verticalLg = SizedBox(height: AppSpacing.lg);
  static const SizedBox verticalXl = SizedBox(height: AppSpacing.xl);
  static const SizedBox verticalXxl = SizedBox(height: AppSpacing.xxl);

  // Horizontal gaps (width), for Rows
  static const SizedBox horizontalXs = SizedBox(width: AppSpacing.xs);
  static const SizedBox horizontalSm = SizedBox(width: AppSpacing.sm);
  static const SizedBox horizontalMd = SizedBox(width: AppSpacing.md);
  static const SizedBox horizontalLg = SizedBox(width: AppSpacing.lg);
  static const SizedBox horizontalXl = SizedBox(width: AppSpacing.xl);
  static const SizedBox horizontalXxl = SizedBox(width: AppSpacing.xxl);
}

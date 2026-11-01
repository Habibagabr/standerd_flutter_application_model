import 'package:flutter/material.dart';

/// Spacing scale for padding, margins and gaps.
abstract final class AppSpacing {
  static const double zero = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 60;
}

EdgeInsets padding({
  double? all,
  double? horizontal,
  double? vertical,
  double? left,
  double? top,
  double? right,
  double? bottom,
}) {
  if (all != null) return EdgeInsets.all(all);
  if (horizontal != null || vertical != null) {
    return EdgeInsets.symmetric(
      horizontal: horizontal ?? AppSpacing.zero,
      vertical: vertical ?? AppSpacing.zero,
    );
  }
  return EdgeInsets.only(
    left: left ?? AppSpacing.zero,
    top: top ?? AppSpacing.zero,
    right: right ?? AppSpacing.zero,
    bottom: bottom ?? AppSpacing.zero,
  );
}

EdgeInsets screenPadding({double? horizontal, double? vertical}) {
  return EdgeInsets.symmetric(
    horizontal: horizontal ?? AppSpacing.md,
    vertical: vertical ?? AppSpacing.lg,
  );
}

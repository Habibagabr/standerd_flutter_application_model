import 'package:flutter/material.dart';
import 'package:standerd_flutter_application_model/core/extensions/app_themes_extension.dart';
import 'package:standerd_flutter_application_model/core/theme/theme.dart';

/// A titled, outlined box that holds one feature inside a module bar.
class DemoSection extends StatelessWidget {
  const DemoSection({
    super.key,
    required this.title,
    required this.child,
    this.note,
  });

  final String title;

  /// What to try / what to look for.
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border.all(color: colors.dividerColor),
        borderRadius: AppRadius.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: AppTextStyles.bodyLarge(
                color: colors.textOnCard,
                weight: AppFontWeights.semiBold,
              ),
            ),
            if (note != null) ...[
              AppGaps.verticalXs,
              Text(
                note!,
                style: AppTextStyles.bodySmall(color: colors.textSecondary),
              ),
            ],
            AppGaps.verticalMd,
            child,
          ],
        ),
      ),
    );
  }
}

/// `label ........ value`, for config and status values.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});

  final String label;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyles.bodyMedium(color: colors.textSecondary),
            ),
          ),
          AppGaps.horizontalSm,
          Expanded(
            flex: 3,
            child: Text(
              '${value ?? '—'}',
              style: AppTextStyles.bodyMedium(
                color: colors.textOnCard,
                weight: AppFontWeights.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A check with a green tick or a red cross.
class CheckRow extends StatelessWidget {
  const CheckRow(this.label, {super.key, required this.ok, this.detail});

  final String label;
  final bool ok;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 18,
            color: ok ? colors.success : colors.error,
          ),
          AppGaps.horizontalSm,
          Expanded(child: Text(label)),
          if (detail != null)
            Text(
              detail!,
              style: AppTextStyles.bodySmall(color: colors.textSecondary),
            ),
        ],
      ),
    );
  }
}

/// The result of the last demo action, in a tinted box.
class ResultBox extends StatelessWidget {
  const ResultBox(this.text, {super.key, this.ok});

  final String? text;

  /// Green when true, red when false, neutral when null.
  final bool? ok;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    final colors = context.appColors;
    final Color tone = switch (ok) {
      true => colors.success,
      false => colors.error,
      null => colors.textSecondary,
    };
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        border: Border.all(color: tone.withValues(alpha: 0.5)),
        borderRadius: AppRadius.control,
      ),
      child: Text(text!, style: AppTextStyles.bodyMedium(color: tone)),
    );
  }
}

/// Buttons that wrap onto several lines.
class DemoButtons extends StatelessWidget {
  const DemoButtons({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: children,
  );
}

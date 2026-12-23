import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../../domain/entities/violation_item.dart';
import '../enums/violation_category.dart';
import '../enums/violation_stage.dart';
import '../tokens/app_tone.dart';
import 'pills.dart';

class ViolationItemCard extends StatelessWidget {
  const ViolationItemCard({super.key, required this.item, this.onTap});

  final ViolationItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final AppThemeColors colors = context.appColors;
    final ToneColors stageColors = item.stage.toneLabel.tone.colors(context);
    final ToneColors dangerColors = AppTone.danger.colors(context);
    final TextStyle secondary = AppTextStyles.bodySmall(
      color: colors.textSecondary,
    );
    final String number = item.displayNumber;
    final String? offenderName = item.offenderName;
    final String? address = item.address;
    final String? returnReason = item.returnReason;
    final int? draftStep = item.draftStep;
    final String? subscriptionNumber = item.subscriptionNumber;
    final double? estimatedValue = item.estimatedValue;

    return Material(
      color: colors.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: colors.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(color: stageColors.foreground),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md + 4,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (number.isNotEmpty) ...[
                        Text(
                          number,
                          style: AppTextStyles.bodyLarge(
                            color: colors.textOnCard,
                            weight: AppFontWeights.bold,
                          ),
                        ),
                        AppGaps.horizontalSm,
                      ],
                      StatusPill(
                        status: item.category.toneLabel,
                        size: PillSize.small,
                      ),
                      const Spacer(),
                      StatusPill(status: item.stage.toneLabel),
                    ],
                  ),
                  AppGaps.verticalXs,
                  Text(
                    item.typeName,
                    style: AppTextStyles.bodyMedium(
                      color: colors.textOnCard,
                      weight: AppFontWeights.semiBold,
                    ),
                  ),
                  if (offenderName != null) ...[
                    AppGaps.verticalXs,
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                        AppGaps.horizontalXs,
                        Expanded(
                          child: Text(
                            offenderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (address != null) ...[
                    AppGaps.verticalXs,
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                        AppGaps.horizontalXs,
                        Expanded(
                          child: Text(
                            address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (returnReason != null) ...[
                    AppGaps.verticalSm,
                    Container(
                      padding: padding(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: dangerColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        tr.returnReasonLabel(returnReason),
                        style: AppTextStyles.bodySmall(
                          color: dangerColors.foreground,
                          weight: AppFontWeights.semiBold,
                        ),
                      ),
                    ),
                  ],
                  if (draftStep != null) ...[
                    AppGaps.verticalXs,
                    Text(
                      tr.draftStepLabel(draftStep, ViolationItem.recordingSteps),
                      style: secondary,
                    ),
                  ],
                  AppGaps.verticalSm,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          [
                            if (subscriptionNumber != null)
                              tr.subscriptionLabel(subscriptionNumber),
                            if (estimatedValue != null)
                              estimatedValue.toMoney(context, currency: 'EGP'),
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: secondary,
                        ),
                      ),
                      Text(
                        (item.returnedAt ?? item.createdAt).listLabel(context),
                        style: secondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

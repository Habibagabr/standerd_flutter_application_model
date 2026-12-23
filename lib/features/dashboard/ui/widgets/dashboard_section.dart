import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/domain/entities/violation_item.dart';
import '../../../../shared/ui/app_ui.dart';

class DashboardSection extends StatelessWidget {
  const DashboardSection({
    super.key,
    required this.title,
    required this.icon,
    required this.items,
    required this.maxItems,
    required this.onViewAll,
    this.showCount = true,
  });

  final String title;
  final IconData icon;
  final List<ViolationItem> items;
  final int maxItems;
  final VoidCallback onViewAll;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final ToneColors brand = AppTone.brand.colors(context);

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: padding(bottom: AppSpacing.sm),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: brand.background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: brand.foreground),
                ),
                AppGaps.horizontalSm,
                Expanded(
                  child: SectionHeader(
                    title,
                    count: showCount ? items.length : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Container(
              padding: padding(all: AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.cardColor,
                borderRadius: AppRadius.card,
                border: Border.all(color: colors.dividerColor),
              ),
              child: Text(
                context.tr.noItems,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(color: colors.textSecondary),
              ),
            ),
          )
        else ...[
          SliverList.separated(
            itemCount: math.min(items.length, maxItems),
            itemBuilder: (_, index) => ViolationItemCard(item: items[index]),
            separatorBuilder: (_, _) => AppGaps.verticalSm,
          ),
          SliverToBoxAdapter(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onViewAll,
                child: Text(context.tr.viewAll),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

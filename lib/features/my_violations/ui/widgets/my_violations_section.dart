import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../shared/domain/entities/violation_item.dart';
import '../../../../shared/ui/app_ui.dart';

class MyViolationsSection extends StatelessWidget {
  const MyViolationsSection({
    super.key,
    required this.title,
    required this.items,
    this.showCount = true,
  });

  final String title;
  final List<ViolationItem> items;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding(bottom: AppSpacing.lg),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: padding(bottom: AppSpacing.sm),
              child: SectionHeader(
                title,
                count: showCount ? items.length : null,
              ),
            ),
          ),
          SliverList.separated(
            itemCount: items.length,
            itemBuilder: (_, index) => ViolationItemCard(item: items[index]),
            separatorBuilder: (_, _) => AppGaps.verticalSm,
          ),
        ],
      ),
    );
  }
}

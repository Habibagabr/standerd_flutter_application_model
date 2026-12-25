import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/domain/entities/violation_item.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../cubit/registrar_my_violations_cubit.dart';
import '../../cubit/registrar_my_violations_state.dart';
import 'my_violations_section.dart';

class RegistrarMyViolationsContent extends StatelessWidget {
  const RegistrarMyViolationsContent({super.key, required this.state});

  final RegistrarMyViolationsState state;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final RegistrarMyViolationsCubit cubit = context
        .read<RegistrarMyViolationsCubit>();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: padding(all: AppSpacing.md),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverList.list(
                children: [
                  if (state case RegistrarMyViolationsLoaded(:final lists)) ...[
                    KpiRow(
                      items: [
                        KpiData(
                          value: '${lists[ViolationFilter.drafts]!.length}',
                          label: tr.filterDrafts,
                          tone: AppTone.brand,
                        ),
                        KpiData(
                          value:
                              '${lists[ViolationFilter.contractViolation]!.length}',
                          label: tr.filterContractViolations,
                          tone: AppTone.info,
                        ),
                        KpiData(
                          value: '${lists[ViolationFilter.encroachment]!.length}',
                          label: tr.kpiEncroachments,
                          tone: AppTone.brand,
                        ),
                        KpiData(
                          value: '${lists[ViolationFilter.notSynced]!.length}',
                          label: tr.stageNotSynced,
                          tone: AppTone.danger,
                        ),
                      ],
                    ),
                    AppGaps.verticalMd,
                  ],
                  AppSearchBar(hint: tr.myViolationsSearchHint),
                  AppGaps.verticalMd,
                  FilterTabs<ViolationFilter>(
                    options: [
                      for (final ViolationFilter filter
                          in ViolationFilter.values)
                        AppOption(filter, filter.label(tr)),
                    ],
                    selected: state.filter,
                    onChanged: cubit.selectFilter,
                  ),
                  AppGaps.verticalLg,
                ],
              ),
              ...switch (state) {
                RegistrarMyViolationsLoading() => const [
                  SliverToBoxAdapter(child: AppLoading()),
                ],
                RegistrarMyViolationsFailure(:final message) => [
                  SliverToBoxAdapter(
                    child: AppStateView(
                      type: ServerErrorState(
                        message: message,
                        onRetry: cubit.load,
                      ),
                    ),
                  ),
                ],
                RegistrarMyViolationsLoaded(
                  :final filter,
                  :final lists,
                  :final completed,
                ) =>
                  [
                    if (lists[filter]!.isEmpty)
                      const SliverToBoxAdapter(
                        child: AppStateView(type: NoResultsState()),
                      )
                    else if (filter == ViolationFilter.all) ...[
                      for (final (String title, List<ViolationItem> items) in [
                        (
                          tr.returnedFromReview,
                          lists[ViolationFilter.returned]!,
                        ),
                        (tr.draftViolations, lists[ViolationFilter.drafts]!),
                        (tr.pendingSync, lists[ViolationFilter.notSynced]!),
                      ])
                        if (items.isNotEmpty)
                          MyViolationsSection(title: title, items: items),
                      if (completed.isNotEmpty)
                        MyViolationsSection(
                          title: tr.completedViolations,
                          items: completed,
                          showCount: false,
                        ),
                    ] else
                      MyViolationsSection(
                        title: filter.label(tr),
                        items: lists[filter]!,
                      ),
                  ],
              },
            ],
          ),
        ),
      ],
    );
  }
}

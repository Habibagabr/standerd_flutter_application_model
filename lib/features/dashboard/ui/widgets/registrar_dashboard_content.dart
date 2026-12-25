import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../cubit/registrar_dashboard_cubit.dart';
import '../../cubit/registrar_dashboard_state.dart';
import 'dashboard_section.dart';

class RegistrarDashboardContent extends StatelessWidget {
  const RegistrarDashboardContent({
    super.key,
    required this.state,
    required this.onViewAll,
  });

  final RegistrarDashboardState state;
  final ValueChanged<ViolationFilter> onViewAll;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: padding(all: AppSpacing.md),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverList.list(
                children: [
                  AppSearchBar(
                    hint: tr.registrarSearchHint,
                    showButton: false,
                    onTap: () {},
                  ),
                  AppGaps.verticalMd,
                  HomeActionCard(
                    icon: Icons.water_drop_outlined,
                    title: tr.createEncroachment,
                    subtitle: tr.encroachmentSubtitle,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.recordViolation,
                      arguments: (
                        category: ViolationCategory.encroachment,
                        draftId: null,
                      ),
                    ),
                  ),
                  AppGaps.verticalSm,
                  HomeActionCard(
                    icon: Icons.description_outlined,
                    title: tr.createContractViolation,
                    subtitle: tr.contractViolationSubtitle,
                    tone: AppTone.dark,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.recordViolation,
                      arguments: (
                        category: ViolationCategory.contractViolation,
                        draftId: null,
                      ),
                    ),
                  ),
                ],
              ),
              const SliverToBoxAdapter(child: AppGaps.verticalLg),
              ...switch (state) {
                RegistrarDashboardLoading() => const [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: AppLoading(),
                    ),
                  ),
                ],
                RegistrarDashboardFailure(:final message) => [
                  SliverToBoxAdapter(
                    child: AppStateView(
                      type: ServerErrorState(
                        message: message,
                        onRetry: context.read<RegistrarDashboardCubit>().load,
                      ),
                    ),
                  ),
                ],
                RegistrarDashboardLoaded(
                  :final pendingSync,
                  :final returned,
                  :final drafts,
                  :final all,
                ) =>
                  [
                    DashboardSection(
                      title: tr.draftViolations,
                      icon: Icons.edit_note_rounded,
                      items: drafts,
                      maxItems: 2,
                      onViewAll: () => onViewAll(ViolationFilter.drafts),
                    ),
                    const SliverToBoxAdapter(child: AppGaps.verticalMd),
                    DashboardSection(
                      title: tr.pendingSync,
                      icon: Icons.sync_rounded,
                      items: pendingSync,
                      maxItems: 2,
                      onViewAll: () => onViewAll(ViolationFilter.notSynced),
                    ),
                    const SliverToBoxAdapter(child: AppGaps.verticalMd),
                    DashboardSection(
                      title: tr.returnedViolations,
                      icon: Icons.undo_rounded,
                      items: returned,
                      maxItems: 2,
                      onViewAll: () => onViewAll(ViolationFilter.returned),
                    ),
                    const SliverToBoxAdapter(child: AppGaps.verticalMd),
                    DashboardSection(
                      title: tr.allMyViolations,
                      icon: Icons.list_alt_rounded,
                      items: all,
                      maxItems: 4,
                      showCount: false,
                      onViewAll: () => onViewAll(ViolationFilter.all),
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

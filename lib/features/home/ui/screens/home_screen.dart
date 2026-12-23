import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../shared/ui/app_ui.dart';
import '../../../account/ui/screens/account_screen.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../../auth/data/models/user_data.dart';
import '../../../auth/ui/widgets/role_gate.dart';
import '../../../dashboard/ui/screens/branch_supervisor_dashboard_screen.dart';
import '../../../dashboard/ui/screens/cut_off_team_dashboard_screen.dart';
import '../../../dashboard/ui/screens/inspector_dashboard_screen.dart';
import '../../../dashboard/ui/screens/registrar_dashboard_screen.dart';
import '../../../dashboard/ui/screens/removal_team_dashboard_screen.dart';
import '../../../dashboard/ui/screens/reviewer_dashboard_screen.dart';
import '../../../dashboard/ui/screens/warning_deliverer_dashboard_screen.dart';
import '../../../my_violations/ui/screens/registrar_my_violations_screen.dart';
import '../../../requests/ui/screens/inspector_requests_screen.dart';
import '../../../sync/ui/screens/registrar_sync_screen.dart';
import '../../../violations/ui/screens/branch_supervisor_violations_screen.dart';
import '../../../violations/ui/screens/cut_off_team_violations_screen.dart';
import '../../../violations/ui/screens/removal_team_violations_screen.dart';
import '../../../violations/ui/screens/reviewer_violations_screen.dart';
import '../../../violations/ui/screens/warning_deliverer_violations_screen.dart';
import '../../cubit/home_cubit.dart';
import '../../cubit/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final UserData? user = context.currentUser;
    final AppRole? role = user?.appRole;

    if (user == null) return const Scaffold();
    if (role == null) return const _NoRoleView();

    return BlocProvider(
      key: ValueKey(role),
      create: (_) => HomeCubit(role),
      child: _HomeView(user: user),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.user});

  final UserData user;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) => AppScaffold(
        header: AppScreenHeader(
          title: state.currentTab.label(tr),
          subtitle: [
            if (user.branch case final branch?) tr.branchName(branch.name),
            user.name,
          ].join(' · '),
        ),
        body: getHomeScreenBody(state, user, context.read<HomeCubit>()),
        navBar: AppBottomNavBar(
          tabs: state.tabs,
          current: state.currentTab,
          onSelected: context.read<HomeCubit>().selectTab,
        ),
      ),
    );
  }
}

Widget getHomeScreenBody(HomeState state, UserData user, HomeCubit cubit) {
  return switch ((state.role, state.currentTab)) {
    (_, AppNavTab.account) => AccountScreen(user: user, role: state.role),
    (AppRole.registrar, AppNavTab.home) => RegistrarDashboardScreen(
      onViewAll: cubit.openMyViolations,
    ),
    (AppRole.reviewer, AppNavTab.home) => const ReviewerDashboardScreen(),
    (AppRole.warningDeliverer, AppNavTab.home) => const WarningDelivererDashboardScreen(),
    (AppRole.cutOffTeam, AppNavTab.home) => const CutOffTeamDashboardScreen(),
    (AppRole.removalTeam, AppNavTab.home) => const RemovalTeamDashboardScreen(),
    (AppRole.inspector, AppNavTab.home) => const InspectorDashboardScreen(),
    (AppRole.branchSupervisor, AppNavTab.home) => const BranchSupervisorDashboardScreen(),
    (AppRole.registrar, AppNavTab.myViolations) => RegistrarMyViolationsScreen(
      initialFilter: state.myViolationsFilter,
    ),
    (AppRole.reviewer, AppNavTab.violations) => const ReviewerViolationsScreen(),
    (AppRole.warningDeliverer, AppNavTab.violations) => const WarningDelivererViolationsScreen(),
    (AppRole.cutOffTeam, AppNavTab.violations) => const CutOffTeamViolationsScreen(),
    (AppRole.removalTeam, AppNavTab.violations) => const RemovalTeamViolationsScreen(),
    (AppRole.branchSupervisor, AppNavTab.violations) => const BranchSupervisorViolationsScreen(),
    (AppRole.inspector, AppNavTab.requests) => const InspectorRequestsScreen(),
    (AppRole.registrar, AppNavTab.sync) => const RegistrarSyncScreen(),
    _ => const SizedBox.shrink(),
  };
}

class _NoRoleView extends StatelessWidget {
  const _NoRoleView();

  @override
  Widget build(BuildContext context) {
    return AppScaffold.scrollable(
      header: AppScreenHeader(title: context.tr.appName),
      children: [
        NoticeBanner(
          tone: AppTone.danger,
          icon: Icons.lock_outline_rounded,
          message: context.tr.noAppRole,
        ),
        AppButton(
          label: context.tr.logout,
          icon: Icons.logout_rounded,
          variant: AppButtonVariant.dangerOutline,
          onPressed: context.read<AuthCubit>().logout,
        ),
      ],
    );
  }
}

import '../../../features/auth/data/models/user_data.dart';
import '../../../l10n/app_localizations.dart';
import 'app_nav_tab.dart';

/// The 7 field users of the app. Each role has its own name, the tag shown
/// on its screens' headers ("شاشة مسجل المخالفات والخلسات") and its own
/// bottom-bar tabs.
///
/// The screen side of the account's [UserRole]: the API says WHO the user
/// is (UserRole), this enum says WHAT they see. Get it with
/// `user.appRole` or `AppRole.fromUserRole(role)`.
enum AppRole {
  registrar([
    AppNavTab.home,
    AppNavTab.myViolations,
    AppNavTab.sync,
    AppNavTab.account,
  ]),
  reviewer([AppNavTab.home, AppNavTab.violations, AppNavTab.account]),
  warningDeliverer([
    AppNavTab.home,
    AppNavTab.violations,
    AppNavTab.account,
  ]),
  cutOffTeam([AppNavTab.home, AppNavTab.violations, AppNavTab.account]),
  removalTeam([AppNavTab.home, AppNavTab.violations, AppNavTab.account]),
  inspector([AppNavTab.home, AppNavTab.requests, AppNavTab.account]),
  branchSupervisor([
    AppNavTab.home,
    AppNavTab.violations,
    AppNavTab.account,
  ]);

  const AppRole(this.tabs);

  /// The screens of an account role; null for [UserRole.unknown], which
  /// gets no field screens. An exhaustive switch: a role added to UserRole
  /// does not compile until it is given its screens here.
  static AppRole? fromUserRole(UserRole role) => switch (role) {
    UserRole.registrar => registrar,
    UserRole.reviewer => reviewer,
    UserRole.warningDeliverer => warningDeliverer,
    UserRole.cutOffTeam => cutOffTeam,
    UserRole.removalTeam => removalTeam,
    UserRole.inspector => inspector,
    UserRole.branchSupervisor => branchSupervisor,
    UserRole.unknown => null,
  };

  /// The bottom-bar tabs, in order (start to end).
  final List<AppNavTab> tabs;

  String label(AppLocalizations tr) => switch (this) {
    registrar => tr.roleRegistrar,
    reviewer => tr.roleReviewer,
    warningDeliverer => tr.roleWarningDeliverer,
    cutOffTeam => tr.roleCutOffTeam,
    removalTeam => tr.roleRemovalTeam,
    inspector => tr.roleInspector,
    branchSupervisor => tr.roleBranchSupervisor,
  };

  /// The tag on top of the header: "شاشة <role>".
  String screenTag(AppLocalizations tr) => tr.roleScreenTag(label(tr));
}

/// `context.currentUser?.appRole` → the logged-in user's screens.
extension UserAppRole on UserData {
  /// Null when the account's role is unknown to this app.
  AppRole? get appRole => AppRole.fromUserRole(role);
}

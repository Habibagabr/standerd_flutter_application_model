import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

/// A tab of the bottom navigation bar. Which tabs a user sees comes from
/// their AppRole.
enum AppNavTab {
  home(Icons.home_outlined, Icons.home_rounded),
  myViolations(Icons.description_outlined, Icons.description_rounded),
  violations(Icons.description_outlined, Icons.description_rounded),
  requests(Icons.assignment_outlined, Icons.assignment_rounded),
  sync(Icons.sync_rounded, Icons.sync_rounded),
  account(Icons.person_outline_rounded, Icons.person_rounded);

  const AppNavTab(this.icon, this.selectedIcon);

  final IconData icon;
  final IconData selectedIcon;

  String label(AppLocalizations tr) => switch (this) {
    home => tr.home,
    myViolations => tr.navMyViolations,
    violations => tr.navViolations,
    requests => tr.navRequests,
    sync => tr.navSync,
    account => tr.navAccount,
  };
}

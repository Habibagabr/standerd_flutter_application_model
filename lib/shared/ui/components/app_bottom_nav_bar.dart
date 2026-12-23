import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../enums/app_nav_tab.dart';
import '../tokens/app_tone.dart';

/// The bottom bar: the role's tabs, the selected one in a soft red pill.
/// Built on Flutter's NavigationBar (accessibility, ripple and the pill
/// indicator come for free); only its look is changed here.
///
/// ```dart
/// AppBottomNavBar(
///   tabs: AppRole.registrar.tabs,
///   current: AppNavTab.sync,
///   badges: {AppNavTab.sync: 3},     // operations waiting to sync
///   onSelected: (tab) => ...,
/// )
/// ```
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.tabs,
    required this.current,
    required this.onSelected,
    this.badges = const {},
  });

  final List<AppNavTab> tabs;
  final AppNavTab current;
  final ValueChanged<AppNavTab> onSelected;

  /// A number on a tab's icon; 0 or missing shows nothing.
  final Map<AppNavTab, int> badges;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final ToneColors brand = AppTone.brand.colors(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.dividerColor)),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: colors.cardColor,
          surfaceTintColor: AppPalette.transparent,
          indicatorColor: brand.background,
          height: 72,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppTextStyles.bodySmall(
                    color: brand.foreground,
                    weight: AppFontWeights.bold,
                  )
                : AppTextStyles.bodySmall(color: colors.textSecondary),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? brand.foreground
                  : colors.textSecondary,
            ),
          ),
        ),
        child: NavigationBar(
          // A tab the role doesn't have selects the first one.
          selectedIndex: tabs.contains(current) ? tabs.indexOf(current) : 0,
          onDestinationSelected: (index) => onSelected(tabs[index]),
          destinations: [
            for (final AppNavTab tab in tabs)
              NavigationDestination(
                icon: _withBadge(tab, Icon(tab.icon)),
                selectedIcon: _withBadge(tab, Icon(tab.selectedIcon)),
                label: tab.label(context.tr),
              ),
          ],
        ),
      ),
    );
  }

  Widget _withBadge(AppNavTab tab, Widget icon) {
    final int count = badges[tab] ?? 0;
    if (count <= 0) return icon;
    return Badge.count(count: count, child: icon);
  }
}

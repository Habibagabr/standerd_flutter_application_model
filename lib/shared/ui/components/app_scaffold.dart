import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';

/// The frame every field screen uses, top to bottom:
///
/// header → (optional) stepper → scrolling body → (optional) action bar
/// → (optional) bottom navigation bar.
///
/// ```dart
/// AppScaffold(
///   header: AppScreenHeader(title: 'المزامنة', ...),
///   body: ListView(children: [...]),
///   bottomActions: BottomActionBar(...),
///   navBar: AppBottomNavBar(...),
/// )
/// ```
///
/// [body] is placed as is: pass a ListView / AppList (they scroll) or use
/// [AppScaffold.scrollable] for a plain column of widgets.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.header,
    required this.body,
    this.stepper,
    this.bottomActions,
    this.navBar,
  });

  /// A column of [children] that scrolls, with the screen's padding and a
  /// gap between items.
  AppScaffold.scrollable({
    super.key,
    required this.header,
    required List<Widget> children,
    this.stepper,
    this.bottomActions,
    this.navBar,
    double gap = AppSpacing.md,
  }) : body = ListView.separated(
         padding: padding(all: AppSpacing.md),
         itemCount: children.length,
         separatorBuilder: (_, _) => SizedBox(height: gap),
         itemBuilder: (_, index) => children[index],
       );

  final Widget header;
  final Widget body;

  /// The WizardProgressHeader of the recording steps.
  final Widget? stepper;
  final Widget? bottomActions;
  final Widget? navBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.tileColor,
      body: Column(
        children: [
          header,
          ?stepper,
          Expanded(child: body),
          ?bottomActions,
        ],
      ),
      bottomNavigationBar: navBar,
    );
  }
}

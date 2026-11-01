import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Content of one onboarding page.
class OnboardingPageModel {
  const OnboardingPageModel({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  /// The three onboarding pages, in the current language.
  static List<OnboardingPageModel> pages(AppLocalizations tr) => [
    OnboardingPageModel(
      icon: Icons.waving_hand_rounded,
      title: tr.onboardingTitle1,
      body: tr.onboardingBody1,
    ),
    OnboardingPageModel(
      icon: Icons.task_alt_rounded,
      title: tr.onboardingTitle2,
      body: tr.onboardingBody2,
    ),
    OnboardingPageModel(
      icon: Icons.notifications_active_rounded,
      title: tr.onboardingTitle3,
      body: tr.onboardingBody3,
    ),
  ];
}

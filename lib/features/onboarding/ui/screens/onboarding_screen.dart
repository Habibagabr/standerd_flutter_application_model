import 'package:flutter/material.dart';

import '../../../../core/cache/cache_helper.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/navigation_extension.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../data/models/onboarding_page_model.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await CacheHelper.setOnboardingSeen();
    if (!mounted) return;
    context.pushReplacementNamed(AppRoutes.login);
  }

  void _next() => _controller.nextPage(
    duration: const Duration(milliseconds: 350),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final List<OnboardingPageModel> pages = OnboardingPageModel.pages(
      context.tr,
    );
    final bool isLast = _current == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: padding(all: AppSpacing.sm),
                child: Visibility(
                  visible: !isLast,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton(
                    onPressed: _finish,
                    child: Text(context.tr.skip),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => _current = index),
                itemBuilder: (_, index) => OnboardingPage(page: pages[index]),
              ),
            ),
            PageIndicator(count: pages.length, current: _current),
            Padding(
              padding: screenPadding(),
              child: SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight,
                child: ElevatedButton(
                  onPressed: isLast ? _finish : _next,
                  child: Text(isLast ? context.tr.getStarted : context.tr.next),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

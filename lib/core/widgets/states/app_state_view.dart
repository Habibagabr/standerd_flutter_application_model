import 'package:flutter/material.dart';

import '../../extensions/app_themes_extension.dart';
import '../../extensions/localization_extension.dart';
import '../../theme/theme.dart';
import 'app_state_type.dart';

/// Icon, title, message and an optional button for an empty or error state,
/// in the app's colors and language. What it shows comes from [type].
class AppStateView extends StatelessWidget {
  const AppStateView({super.key, required this.type, this.actionLabel});

  final AppStateType type;

  /// Button text; defaults to "Retry" (or "Login" for [UnauthorizedState]).
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final tr = context.tr;

    final (
      IconData icon,
      Color color,
      String defaultTitle,
      String defaultMessage,
      VoidCallback? onAction,
    ) = switch (type) {
      EmptyState() => (
        Icons.inbox_outlined,
        colors.info,
        tr.emptyTitle,
        tr.emptyMessage,
        null,
      ),
      NoResultsState() => (
        Icons.search_off_rounded,
        colors.info,
        tr.noResultsTitle,
        tr.noResultsMessage,
        null,
      ),
      NetworkErrorState(:final onRetry) => (
        Icons.wifi_off_rounded,
        colors.warning,
        tr.networkErrorTitle,
        tr.networkErrorMessage,
        onRetry,
      ),
      ServerErrorState(:final onRetry) => (
        Icons.cloud_off_rounded,
        colors.error,
        tr.serverErrorTitle,
        tr.serverErrorMessage,
        onRetry,
      ),
      TimeoutState(:final onRetry) => (
        Icons.hourglass_empty_rounded,
        colors.warning,
        tr.timeoutTitle,
        tr.timeoutMessage,
        onRetry,
      ),
      UnauthorizedState(:final onLogin) => (
        Icons.lock_clock_outlined,
        colors.buttonColor,
        tr.unauthorizedTitle,
        tr.unauthorizedMessage,
        onLogin,
      ),
    };

    final bool isLogin = type is UnauthorizedState;

    // Scrolls when the space is short (a small card, the keyboard open).
    return Center(
      child: SingleChildScrollView(
        padding: padding(all: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: padding(all: AppSpacing.lg),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: color),
            ),
            AppGaps.verticalLg,
            Text(
              type.title ?? defaultTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineSmall(
                color: colors.textOnBackground,
              ),
            ),
            AppGaps.verticalSm,
            Text(
              type.message ?? defaultMessage,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(color: colors.textSecondary),
            ),
            if (onAction != null) ...[
              AppGaps.verticalLg,
              ElevatedButton.icon(
                onPressed: onAction,
                icon: Icon(
                  isLogin ? Icons.login_rounded : Icons.refresh_rounded,
                ),
                label: Text(actionLabel ?? (isLogin ? tr.login : tr.retry)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

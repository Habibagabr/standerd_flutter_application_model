import 'package:flutter/material.dart';

import 'app_loading.dart';
import 'app_state_type.dart';
import 'app_state_view.dart';

enum AppViewStatus {
  loading,
  success,
  empty,
  noResults,
  networkError,
  serverError,
  timeout,
  unauthorized,
}

class AppStateBuilder extends StatelessWidget {
  const AppStateBuilder({
    super.key,
    required this.status,
    required this.onSuccess,
    this.onRetry,
    this.onLogin,
    this.errorMessage,
    this.emptyMessage,
    this.loadingMessage,
  });

  final AppViewStatus status;

  /// widget builder means : variable carries function inside it this function responsible for build the widget
  final WidgetBuilder onSuccess;

  /// Retry button for the error states.
  final VoidCallback? onRetry;

  /// Login button for [AppViewStatus.unauthorized].
  final VoidCallback? onLogin;

  /// Replaces the default text of the error states (e.g. the server's message).
  final String? errorMessage;
  final String? emptyMessage;
  final String? loadingMessage;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      AppViewStatus.loading => AppLoading(message: loadingMessage),
      AppViewStatus.success => onSuccess(context),
      AppViewStatus.empty => AppStateView(
        type: EmptyState(message: emptyMessage),
      ),
      AppViewStatus.noResults => const AppStateView(type: NoResultsState()),
      AppViewStatus.networkError => AppStateView(
        type: NetworkErrorState(onRetry: onRetry, message: errorMessage),
      ),
      AppViewStatus.serverError => AppStateView(
        type: ServerErrorState(onRetry: onRetry, message: errorMessage),
      ),
      AppViewStatus.timeout => AppStateView(
        type: TimeoutState(onRetry: onRetry),
      ),
      AppViewStatus.unauthorized => AppStateView(
        type: UnauthorizedState(onLogin: onLogin),
      ),
    };
  }
}

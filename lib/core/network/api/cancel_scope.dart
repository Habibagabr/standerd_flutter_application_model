import 'package:dio/dio.dart';

/// Tokens for requests that are not tied to a screen.
///
/// Every request takes a `CancelToken`. A screen's cubit passes its own
/// (`CancelOnClose.cancelToken`), cancelled when the screen closes. A
/// request that must outlive screens (an app-wide cubit, start-up, logout)
/// passes [app] instead: a deliberate, searchable choice.
///
/// Never write `CancelToken()` by hand to satisfy the parameter: a token
/// nobody cancels hides that the request outlives its screen.
abstract final class CancelScope {
  /// Lives as long as the app; never cancelled.
  static final CancelToken app = CancelToken();
}

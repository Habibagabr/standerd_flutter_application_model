import 'package:flutter/material.dart';

extension NavigationExtension on BuildContext {
  NavigatorState get _navigator => Navigator.of(this);

  /// Opens [routeName] on top of the current page.
  Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) => _navigator.pushNamed<T>(routeName, arguments: arguments);

  /// Replaces the current page with [routeName] (no way back to it).
  Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    Object? arguments,
    TO? result,
  }) => _navigator.pushReplacementNamed<T, TO>(
    routeName,
    arguments: arguments,
    result: result,
  );

  /// Opens [routeName] and clears every page under it, e.g. after login or
  /// logout.
  Future<T?> pushNamedAndClearStack<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) => _navigator.pushNamedAndRemoveUntil<T>(
    routeName,
    (_) => false,
    arguments: arguments,
  );

  /// Closes the current page, returning [result] to the page under it.
  void pop<T extends Object?>([T? result]) => _navigator.pop<T>(result);

  /// Closes the current page only if there is one to go back to.
  Future<bool> maybePop<T extends Object?>([T? result]) =>
      _navigator.maybePop<T>(result);

  /// Whether there is a page to go back to.
  bool get canPop => _navigator.canPop();

  /// Goes back until [routeName] is on top.
  void popUntilNamed(String routeName) =>
      _navigator.popUntil(ModalRoute.withName(routeName));

  /// Goes back to the first page of the stack.
  void popToFirst() => _navigator.popUntil((route) => route.isFirst);

  /// Arguments passed to the current route, cast to [T].
  T? routeArguments<T>() => ModalRoute.of(this)?.settings.arguments as T?;
}

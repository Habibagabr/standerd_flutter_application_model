import 'package:flutter/material.dart';

sealed class AppStateType {
  const AppStateType({this.title, this.message});

  final String? title;

  final String? message;
}

/// The list or page has no data yet.
final class EmptyState extends AppStateType {
  const EmptyState({super.title, super.message});
}

/// A search or filter matched nothing.
final class NoResultsState extends AppStateType {
  const NoResultsState({super.title, super.message});
}

/// No internet connection.
final class NetworkErrorState extends AppStateType {
  const NetworkErrorState({this.onRetry, super.title, super.message});

  final VoidCallback? onRetry;
}

/// The server failed or answered with something unexpected.
final class ServerErrorState extends AppStateType {
  const ServerErrorState({this.onRetry, super.title, super.message});

  final VoidCallback? onRetry;
}

/// The request took too long.
final class TimeoutState extends AppStateType {
  const TimeoutState({this.onRetry, super.title, super.message});

  final VoidCallback? onRetry;
}

/// The session ended; the user must log in again.
final class UnauthorizedState extends AppStateType {
  const UnauthorizedState({this.onLogin, super.title, super.message});

  final VoidCallback? onLogin;
}

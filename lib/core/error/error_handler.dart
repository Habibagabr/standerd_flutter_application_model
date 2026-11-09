import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../cubits/main_app_cubit/main_app_cubit.dart';
import '../di/injection.dart';
import 'api_error_type.dart';
import 'app_failure.dart';

abstract final class ErrorHandler {
  static AppFailure handle(
    Object error, {
    Locale? locale,
    Map<ApiErrorType, String Function(AppLocalizations tr)>? messages,
  }) {
    final AppLocalizations tr = lookupAppLocalizations(
      locale ?? _currentLocale,
    );

    // Already mapped (e.g. an ApiFailure): only [messages] may change it.
    final AppFailure failure = switch (error) {
      AppFailure() => error,
      DioException() => _fromDio(error, tr),
      SocketException() => _failure(ApiErrorType.noInternet, tr),
      TlsException() => _failure(ApiErrorType.badCertificate, tr),
      TimeoutException() => _failure(ApiErrorType.timeout, tr),
      _ => _failure(ApiErrorType.unknown, tr),
    };

    final String Function(AppLocalizations)? custom = messages?[failure.type];
    if (custom == null) return failure;
    return AppFailure(
      type: failure.type,
      message: custom(tr),
      statusCode: failure.statusCode,
      serverMessage: failure.serverMessage,
    );
  }

  /// Translated text for [type].
  static String messageFor(ApiErrorType type, AppLocalizations tr) =>
      switch (type) {
        ApiErrorType.noInternet => tr.errorNoInternet,
        ApiErrorType.timeout => tr.errorTimeout,
        ApiErrorType.badCertificate => tr.errorBadCertificate,
        ApiErrorType.cancelled => tr.errorCancelled,
        ApiErrorType.badRequest => tr.errorBadRequest,
        ApiErrorType.unauthorized => tr.errorUnauthorized,
        ApiErrorType.forbidden => tr.errorForbidden,
        ApiErrorType.notFound => tr.errorNotFound,
        ApiErrorType.conflict => tr.errorConflict,
        ApiErrorType.validation => tr.errorValidation,
        ApiErrorType.tooManyRequests => tr.errorTooManyRequests,
        ApiErrorType.server => tr.errorServer,
        ApiErrorType.serviceUnavailable => tr.errorServiceUnavailable,
        ApiErrorType.unknown => tr.errorUnknown,
      };

  static AppFailure _fromDio(DioException error, AppLocalizations tr) {
    final ApiErrorType type = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => ApiErrorType.timeout,
      DioExceptionType.badCertificate => ApiErrorType.badCertificate,
      DioExceptionType.cancel => ApiErrorType.cancelled,
      // A failed TLS check (e.g. SSL pinning) is not "no internet".
      DioExceptionType.connectionError || DioExceptionType.unknown
          when error.error is TlsException =>
        ApiErrorType.badCertificate,
      DioExceptionType.connectionError => ApiErrorType.noInternet,
      DioExceptionType.badResponse => ApiErrorType.fromStatusCode(
        error.response?.statusCode,
      ),
      DioExceptionType.unknown =>
        error.error is SocketException
            ? ApiErrorType.noInternet
            : ApiErrorType.unknown,
    };

    return _failure(
      type,
      tr,
      statusCode: error.response?.statusCode,
      serverMessage: _serverMessage(error.response?.data),
    );
  }

  static AppFailure _failure(
    ApiErrorType type,
    AppLocalizations tr, {
    int? statusCode,
    String? serverMessage,
  }) => AppFailure(
    type: type,
    message: messageFor(type, tr),
    statusCode: statusCode,
    serverMessage: serverMessage,
  );

  /// The server's text from common body shapes:
  /// `{"message": "..."}`, `{"error": "..."}`, `{"errors": ["..."]}`,
  /// `{"errors": {"email": ["..."]}}`, or a plain string body.
  static String? _serverMessage(Object? data) {
    if (data is String) return data.trim().isEmpty ? null : data;
    if (data is! Map) return null;

    for (final String key in const ['message', 'error', 'msg']) {
      final Object? value = data[key];
      if (value is String && value.isNotEmpty) return value;
    }

    final Object? errors = data['errors'];
    if (errors is List && errors.isNotEmpty) return errors.first.toString();
    if (errors is Map && errors.isNotEmpty) {
      final Object? first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      return first?.toString();
    }
    return null;
  }

  static Locale get _currentLocale => getIt.isRegistered<MainAppCubit>()
      ? getIt<MainAppCubit>().state.locale
      : const Locale('en');
}

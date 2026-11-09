import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/error/error.dart';
import 'package:standerd_flutter_application_model/l10n/app_localizations.dart';

const Locale en = Locale('en');
const Locale ar = Locale('ar');

final RequestOptions request = RequestOptions(path: '/orders');

/// A Dio error for a server answer with [statusCode] and [data].
DioException response(int statusCode, [Object? data]) => DioException(
  requestOptions: request,
  type: DioExceptionType.badResponse,
  response: Response(
    requestOptions: request,
    statusCode: statusCode,
    data: data,
  ),
);

DioException ofType(DioExceptionType type, [Object? error]) =>
    DioException(requestOptions: request, type: type, error: error);

void main() {
  group('Status codes', () {
    final Map<int, ApiErrorType> expected = {
      400: ApiErrorType.badRequest,
      401: ApiErrorType.unauthorized,
      403: ApiErrorType.forbidden,
      404: ApiErrorType.notFound,
      408: ApiErrorType.timeout,
      409: ApiErrorType.conflict,
      418: ApiErrorType.badRequest,
      422: ApiErrorType.validation,
      429: ApiErrorType.tooManyRequests,
      500: ApiErrorType.server,
      501: ApiErrorType.server,
      502: ApiErrorType.serviceUnavailable,
      503: ApiErrorType.serviceUnavailable,
      504: ApiErrorType.serviceUnavailable,
    };

    for (final MapEntry(key: code, value: type) in expected.entries) {
      test('$code → ${type.name}', () {
        final failure = ErrorHandler.handle(response(code), locale: en);
        expect(failure.type, type);
        expect(failure.statusCode, code);
      });
    }
  });

  group('Dio error types', () {
    final Map<DioExceptionType, ApiErrorType> expected = {
      DioExceptionType.connectionTimeout: ApiErrorType.timeout,
      DioExceptionType.sendTimeout: ApiErrorType.timeout,
      DioExceptionType.receiveTimeout: ApiErrorType.timeout,
      DioExceptionType.transformTimeout: ApiErrorType.timeout,
      DioExceptionType.badCertificate: ApiErrorType.badCertificate,
      DioExceptionType.cancel: ApiErrorType.cancelled,
      DioExceptionType.connectionError: ApiErrorType.noInternet,
      DioExceptionType.unknown: ApiErrorType.unknown,
    };

    for (final MapEntry(key: dioType, value: type) in expected.entries) {
      test('${dioType.name} → ${type.name}', () {
        expect(ErrorHandler.handle(ofType(dioType), locale: en).type, type);
      });
    }

    test('unknown caused by a SocketException is no internet', () {
      final failure = ErrorHandler.handle(
        ofType(DioExceptionType.unknown, const SocketException('offline')),
        locale: en,
      );
      expect(failure.type, ApiErrorType.noInternet);
      expect(failure.isConnectionProblem, true);
    });
  });

  group('Messages follow the language', () {
    test('English', () {
      expect(
        ErrorHandler.handle(response(404), locale: en).message,
        'What you are looking for was not found.',
      );
      expect(
        ErrorHandler.handle(
          ofType(DioExceptionType.connectionError),
          locale: en,
        ).message,
        'No internet connection. Check your connection and try again.',
      );
    });

    test('Arabic', () {
      expect(
        ErrorHandler.handle(response(404), locale: ar).message,
        'لم يتم العثور على ما تبحث عنه.',
      );
      expect(
        ErrorHandler.handle(response(401), locale: ar).message,
        'انتهت جلستك. سجّل الدخول مرة أخرى.',
      );
    });

    test('Without a locale it uses the app language (English by default)', () {
      expect(ErrorHandler.handle(response(500)).message, contains('server'));
    });

    test('Every error type has a message in both languages', () {
      for (final type in ApiErrorType.values) {
        final failure = ErrorHandler.handle(
          AppFailure(type: type, message: ''),
        );
        expect(failure.type, type);
      }
      for (final code in [400, 401, 403, 404, 409, 422, 429, 500, 503]) {
        expect(
          ErrorHandler.handle(response(code), locale: en).message,
          isNotEmpty,
        );
        expect(
          ErrorHandler.handle(response(code), locale: ar).message,
          isNotEmpty,
        );
      }
    });
  });

  group('Server message from the body', () {
    String? serverMessage(Object? data) =>
        ErrorHandler.handle(response(422, data), locale: en).serverMessage;

    test('reads the common shapes', () {
      expect(serverMessage({'message': 'Email taken'}), 'Email taken');
      expect(serverMessage({'error': 'Bad token'}), 'Bad token');
      expect(
        serverMessage({
          'errors': ['First problem'],
        }),
        'First problem',
      );
      expect(
        serverMessage({
          'errors': {
            'email': ['Email is invalid'],
          },
        }),
        'Email is invalid',
      );
      expect(serverMessage('Plain text error'), 'Plain text error');
      expect(serverMessage(null), isNull);
      expect(serverMessage({'data': 1}), isNull);
    });

    test('the translated message is kept alongside it', () {
      final failure = ErrorHandler.handle(
        response(422, {'message': 'Email taken'}),
        locale: ar,
      );
      expect(failure.serverMessage, 'Email taken');
      expect(failure.message, 'بعض البيانات التي أدخلتها غير صالحة.');
    });
  });

  group('Other errors', () {
    test('SocketException → no internet', () {
      expect(
        ErrorHandler.handle(const SocketException('x'), locale: en).type,
        ApiErrorType.noInternet,
      );
    });

    test('TimeoutException → timeout', () {
      expect(
        ErrorHandler.handle(TimeoutException('x'), locale: en).type,
        ApiErrorType.timeout,
      );
    });

    test('Anything else → unknown', () {
      expect(
        ErrorHandler.handle(Exception('x'), locale: en).message,
        'Something went wrong. Please try again.',
      );
    });

    test('An AppFailure passes through unchanged', () {
      const failure = AppFailure(type: ApiErrorType.conflict, message: 'm');
      expect(identical(ErrorHandler.handle(failure), failure), true);
    });

    test('AppFailure is an Exception whose text is the message', () {
      final failure = ErrorHandler.handle(response(403), locale: en);
      expect(failure, isA<Exception>());
      expect(failure.toString(), failure.message);
      expect(failure.isUnauthorized, false);
      expect(ErrorHandler.handle(response(401)).isUnauthorized, true);
    });
  });

  group('Per-call messages', () {
    final Map<ApiErrorType, String Function(AppLocalizations)> messages = {
      ApiErrorType.unauthorized: (tr) => tr.errorInvalidCredentials,
    };

    test('replace the text of the given type, in both languages', () {
      final english = ErrorHandler.handle(
        response(401),
        locale: en,
        messages: messages,
      );
      expect(english.message, 'Wrong email or password.');
      expect(english.type, ApiErrorType.unauthorized);
      expect(english.statusCode, 401);

      expect(
        ErrorHandler.handle(
          response(401),
          locale: ar,
          messages: messages,
        ).message,
        'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
      );
    });

    test('leave every other type alone', () {
      expect(
        ErrorHandler.handle(
          response(500),
          locale: en,
          messages: messages,
        ).message,
        'Something went wrong on the server. Please try again later.',
      );
    });

    test('only apply to that call', () {
      ErrorHandler.handle(response(401), locale: en, messages: messages);
      expect(
        ErrorHandler.handle(response(401), locale: en).message,
        'Your session has ended. Please log in again.',
      );
    });
  });
}

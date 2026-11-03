import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';

/// [sent] of [total] bytes of the request body have gone out.
typedef UploadProgressCallback = void Function(int sent, int total);

/// Sends one file to the server.
abstract interface class FileUploader {
  /// Completes when the server accepted the file; throws when it failed.
  /// Cancelling [cancelToken] stops it with a [DioException] of type
  /// [DioExceptionType.cancel].
  Future<void> upload(
    XFile file, {
    required String fileName,
    required int length,
    required CancelToken cancelToken,
    UploadProgressCallback? onProgress,
  });
}

/// Nothing was sent for too long: the connection is stuck.
class UploadStalledException implements Exception {
  const UploadStalledException(this.after);

  final Duration after;

  @override
  String toString() => 'UploadStalledException: no progress for $after';
}

/// Uploads with Dio as `multipart/form-data`, made for large files:
///
/// - the file is streamed from disk, never loaded into memory;
/// - Dio's send timeout is off (it limits the *whole* upload, so a large
///   file on a slow network would always fail); instead the upload stops
///   when no byte goes out for [stallTimeout];
/// - uses the app's Dio, so the token, language and 401 handling apply.
class DioFileUploader implements FileUploader {
  DioFileUploader(
    this._dio, {
    required this.path,
    this.fieldName = 'file',
    this.fields = const {},
    this.stallTimeout = const Duration(seconds: 60),
    this.responseTimeout = const Duration(minutes: 2),
  });

  final Dio _dio;

  /// The API path, e.g. ApiEndpoints.upload.
  final String path;

  /// The form field the server reads the file from.
  final String fieldName;

  /// Extra form fields sent with the file.
  final Map<String, Object> fields;
  final Duration stallTimeout;

  /// How long the server may take to answer after the last byte.
  final Duration responseTimeout;

  @override
  Future<void> upload(
    XFile file, {
    required String fileName,
    required int length,
    required CancelToken cancelToken,
    UploadProgressCallback? onProgress,
  }) async {
    // Its own token so a stall can stop it without touching the caller's.
    final CancelToken request = CancelToken();
    unawaited(cancelToken.whenCancel.then((e) => request.cancel(e.message)));
    bool stalled = false;
    Timer? watchdog;
    void watch() {
      watchdog?.cancel();
      watchdog = Timer(stallTimeout, () {
        stalled = true;
        request.cancel('stalled');
      });
    }

    final FormData form = FormData.fromMap({
      ...fields,
      fieldName: MultipartFile.fromStream(
        () => file.openRead(),
        length,
        filename: fileName,
      ),
    });

    watch();
    try {
      await _dio.post<Object?>(
        path,
        data: form,
        cancelToken: request,
        options: Options(
          sendTimeout: Duration.zero,
          receiveTimeout: responseTimeout,
        ),
        onSendProgress: (sent, total) {
          // All sent: now only the server's answer is awaited.
          sent >= total ? watchdog?.cancel() : watch();
          onProgress?.call(sent, total);
        },
      );
    } on DioException catch (e) {
      if (stalled && e.type == DioExceptionType.cancel) {
        throw UploadStalledException(stallTimeout);
      }
      rethrow;
    } finally {
      watchdog?.cancel();
    }
  }
}

/// Pretends to upload at [bytesPerSecond]: for demos and tests, until the
/// API exists.
class SimulatedFileUploader implements FileUploader {
  SimulatedFileUploader({
    this.bytesPerSecond = 2 * 1024 * 1024,
    this.step = const Duration(milliseconds: 100),
    this.failAtProgress,
  });

  final int bytesPerSecond;
  final Duration step;

  /// Fails with a connection error when this share (0–1) is reached.
  double? failAtProgress;

  @override
  Future<void> upload(
    XFile file, {
    required String fileName,
    required int length,
    required CancelToken cancelToken,
    UploadProgressCallback? onProgress,
  }) async {
    final int perStep = (bytesPerSecond * step.inMilliseconds / 1000).ceil();
    int sent = 0;
    while (sent < length) {
      await Future<void>.delayed(step);
      if (cancelToken.isCancelled) {
        throw DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.cancel,
        );
      }
      sent = (sent + perStep).clamp(0, length);
      onProgress?.call(sent, length);
      final double? failAt = failAtProgress;
      if (failAt != null && sent >= length * failAt) {
        throw DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'simulated failure',
        );
      }
    }
  }
}

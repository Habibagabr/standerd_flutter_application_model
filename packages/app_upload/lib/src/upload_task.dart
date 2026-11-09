import 'package:flutter/foundation.dart';

enum UploadStatus {
  /// Picked, waiting for a free slot (only a few upload at once).
  queued,
  uploading,
  completed,
  failed,

  /// Stopped by the user.
  cancelled,

  /// Not completed because the user left the app (or the app was closed)
  /// before it finished. Uploads never continue in the background.
  interrupted;

  /// Waiting or uploading: can be cancelled, not retried or dismissed.
  bool get isActive => this == queued || this == uploading;
}

/// One file being (or that was being) uploaded, for the UI.
@immutable
class UploadTask {
  const UploadTask({
    required this.id,
    required this.fileName,
    required this.totalBytes,
    this.sentBytes = 0,
    this.status = UploadStatus.uploading,
    this.error,
    this.canRetry = true,
  });

  final String id;
  final String fileName;
  final int totalBytes;
  final int sentBytes;
  final UploadStatus status;

  /// Why it failed, for ErrorHandler (only when [status] is failed).
  final Object? error;

  /// False when the file can no longer be read (e.g. after the app was
  /// closed): the user has to pick it again.
  final bool canRetry;

  /// 0.0 – 1.0.
  double get progress =>
      totalBytes <= 0 ? 0 : (sentBytes / totalBytes).clamp(0.0, 1.0);

  int get percent => (progress * 100).floor();

  static const Set<String> imageExtensions = {
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
    'bmp',
    'heic',
    'heif',
  };

  /// A photo, by its file extension: the UI can show and open it.
  bool get isImage {
    final int dot = fileName.lastIndexOf('.');
    return dot != -1 &&
        imageExtensions.contains(fileName.substring(dot + 1).toLowerCase());
  }

  UploadTask copyWith({
    int? sentBytes,
    UploadStatus? status,
    Object? error,
    bool? canRetry,
  }) => UploadTask(
    id: id,
    fileName: fileName,
    totalBytes: totalBytes,
    sentBytes: sentBytes ?? this.sentBytes,
    status: status ?? this.status,
    error: error,
    canRetry: canRetry ?? this.canRetry,
  );

  @override
  String toString() =>
      'UploadTask($fileName, ${status.name}, $percent% of $totalBytes B)';
}

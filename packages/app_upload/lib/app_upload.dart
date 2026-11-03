/// Uploading files (large ones too) with progress, cancel and retry.
///
/// Uploads run only while the app is on screen: leaving the app stops them
/// as "interrupted", so the UI can tell the user they did not complete.
library;

export 'package:cross_file/cross_file.dart' show XFile;
export 'package:file_picker/file_picker.dart' show FileType;

export 'src/file_uploader.dart';
export 'src/upload_controller.dart';
export 'src/upload_record_store.dart';
export 'src/upload_task.dart';

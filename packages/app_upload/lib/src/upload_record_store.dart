import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// An upload that has not completed yet, saved so the app can tell the user
/// after it was closed in the middle of it.
class UploadRecord {
  const UploadRecord({
    required this.id,
    required this.fileName,
    required this.totalBytes,
    this.path,
  });

  factory UploadRecord.fromJson(Map<String, dynamic> json) => UploadRecord(
    id: json['id'] as String,
    fileName: json['fileName'] as String,
    totalBytes: json['totalBytes'] as int,
    path: json['path'] as String?,
  );

  final String id;
  final String fileName;
  final int totalBytes;

  /// Where the file is on disk, to retry it; null when unknown.
  final String? path;

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileName': fileName,
    'totalBytes': totalBytes,
    'path': path,
  };
}

abstract interface class UploadRecordStore {
  Future<List<UploadRecord>> load();

  Future<void> save(UploadRecord record);

  Future<void> remove(String id);
}

/// Keeps the records in shared preferences, under its own key.
class SharedPrefsUploadRecordStore implements UploadRecordStore {
  SharedPrefsUploadRecordStore({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const String key = 'app_upload.unfinished';

  final SharedPreferencesAsync _prefs;

  @override
  Future<List<UploadRecord>> load() async {
    final String? json = await _prefs.getString(key);
    if (json == null) return [];
    try {
      return [
        for (final Object? item in jsonDecode(json) as List<Object?>)
          UploadRecord.fromJson(item! as Map<String, dynamic>),
      ];
    } catch (_) {
      await _prefs.remove(key);
      return [];
    }
  }

  @override
  Future<void> save(UploadRecord record) async {
    final List<UploadRecord> records = await load()
      ..removeWhere((r) => r.id == record.id)
      ..add(record);
    await _write(records);
  }

  @override
  Future<void> remove(String id) async {
    final List<UploadRecord> records = await load();
    if (!records.any((r) => r.id == id)) return;
    await _write(records..removeWhere((r) => r.id == id));
  }

  Future<void> _write(List<UploadRecord> records) => records.isEmpty
      ? _prefs.remove(key)
      : _prefs.setString(
          key,
          jsonEncode([for (final r in records) r.toJson()]),
        );
}

/// For tests.
class InMemoryUploadRecordStore implements UploadRecordStore {
  final Map<String, UploadRecord> records = {};

  @override
  Future<List<UploadRecord>> load() async => records.values.toList();

  @override
  Future<void> save(UploadRecord record) async => records[record.id] = record;

  @override
  Future<void> remove(String id) async => records.remove(id);
}

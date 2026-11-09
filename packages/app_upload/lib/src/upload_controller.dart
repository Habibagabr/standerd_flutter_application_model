import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'file_uploader.dart';
import 'upload_record_store.dart';
import 'upload_task.dart';

/// The app's uploads, newest first, for the UI.
///
/// Uploads only run while the app is on screen. When the user leaves the
/// app, the running uploads stop and become [UploadStatus.interrupted];
/// [takeUnseenInterruptions] tells the UI so it can say so when the user
/// comes back. An upload cut off because the app was closed is found again
/// by [restore] on the next start.
///
/// Many files can be added at once; [maxConcurrent] upload together and
/// the rest wait as [UploadStatus.queued], so large files do not split the
/// connection between too many uploads.
class UploadController extends Cubit<List<UploadTask>> {
  UploadController({
    required this._uploader,
    required this._store,
    this.maxConcurrent = 3,
    bool watchAppLifecycle = true,
  }) : assert(maxConcurrent > 0),
       super(const []) {
    if (watchAppLifecycle) {
      _lifecycle = AppLifecycleListener(onHide: appLeft);
    }
  }

  final FileUploader _uploader;
  final UploadRecordStore _store;
  final int maxConcurrent;
  AppLifecycleListener? _lifecycle;

  final Map<String, XFile> _files = {};
  final Map<String, CancelToken> _running = {};

  /// Why a running upload was stopped on purpose.
  final Map<String, UploadStatus> _stopReasons = {};
  final List<UploadTask> _unseenInterruptions = [];
  int _openSystemScreens = 0;
  int _nextId = 0;

  bool get hasActiveUploads => _running.isNotEmpty;

  /// The local file of an upload, to show it (e.g. a photo); null when it
  /// is no longer known.
  XFile? fileFor(String id) => _files[id];

  /// Finds uploads the app was closed in the middle of, as interrupted.
  /// Call once at start-up.
  Future<void> restore() async {
    for (final UploadRecord record in await _store.load()) {
      if (state.any((t) => t.id == record.id)) continue;
      final String? path = record.path;
      if (path != null) _files[record.id] = XFile(path);
      final UploadTask task = UploadTask(
        id: record.id,
        fileName: record.fileName,
        totalBytes: record.totalBytes,
        status: UploadStatus.interrupted,
        canRetry: path != null,
      );
      _unseenInterruptions.add(task);
      emit([task, ...state]);
    }
  }

  /// Lets the user pick files (several at once unless [allowMultiple] is
  /// false) and uploads them. Empty when they backed out.
  Future<List<UploadTask>> pickAndUpload({
    bool allowMultiple = true,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
  }) async {
    final List<PlatformFile> picked = await whileInSystemScreen(
      () async => allowMultiple
          ? await FilePicker.pickFiles(
              type: type,
              allowedExtensions: allowedExtensions,
            )
          : [
              ?await FilePicker.pickFile(
                type: type,
                allowedExtensions: allowedExtensions,
              ),
            ],
    );
    return [
      for (final PlatformFile file in picked)
        await upload(
          file.xFile,
          name: file.name,
          length: file.lengthSync() ?? await file.length(),
        ),
    ];
  }

  /// Runs [action] (a file picker, the camera, …) without the app counting
  /// as left: its screen covers the app, but the user has not gone.
  Future<T> whileInSystemScreen<T>(Future<T> Function() action) async {
    _openSystemScreens++;
    try {
      return await action();
    } finally {
      _openSystemScreens--;
    }
  }

  /// Uploads [file], now or when a slot frees up; its progress shows in
  /// [state]. [name] overrides the file name (a picked file may have none
  /// on disk).
  Future<UploadTask> upload(XFile file, {String? name, int? length}) async {
    final UploadTask task = UploadTask(
      id: '${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
      fileName: name ?? file.name,
      totalBytes: length ?? await file.length(),
      status: UploadStatus.queued,
    );
    _files[task.id] = file;
    emit([task, ...state]);
    await _enqueue(task);
    return _task(task.id) ?? task;
  }

  /// Saved first, so an upload still waiting is not lost if the app closes.
  Future<void> _enqueue(UploadTask task) async {
    final XFile file = _files[task.id]!;
    await _store.save(
      UploadRecord(
        id: task.id,
        fileName: task.fileName,
        totalBytes: task.totalBytes,
        path: file.path.isEmpty ? null : file.path,
      ),
    );
    _startNext();
  }

  /// Starts waiting uploads, oldest first, while there are free slots.
  void _startNext() {
    if (isClosed) return;
    // The list is newest first.
    for (final UploadTask task in state.reversed.toList()) {
      if (_running.length >= maxConcurrent) return;
      if (task.status != UploadStatus.queued) continue;
      _running[task.id] = CancelToken();
      _update(task.id, (t) => t.copyWith(status: UploadStatus.uploading));
      unawaited(_run(task));
    }
  }

  Future<void> _run(UploadTask task) async {
    final XFile file = _files[task.id]!;
    final CancelToken token = _running[task.id]!;

    int lastPercent = -1;
    try {
      await _uploader.upload(
        file,
        fileName: task.fileName,
        length: task.totalBytes,
        cancelToken: token,
        onProgress: (sent, total) {
          if (total <= 0) return;
          final int sentBytes = (task.totalBytes * sent / total).round();
          final int percent = (sent * 100 / total).floor();
          // One rebuild per percent, not one per network packet.
          if (percent == lastPercent) return;
          lastPercent = percent;
          _update(task.id, (t) => t.copyWith(sentBytes: sentBytes));
        },
      );
      _update(
        task.id,
        (t) => t.copyWith(
          status: UploadStatus.completed,
          sentBytes: task.totalBytes,
        ),
      );
      await _store.remove(task.id);
    } catch (error) {
      final UploadStatus status = _stopReasons[task.id] ?? UploadStatus.failed;
      _update(
        task.id,
        (t) => t.copyWith(
          status: status,
          error: status == UploadStatus.failed ? error : null,
        ),
      );
      // Unfinished ones stay saved until the user retries or dismisses.
      if (status == UploadStatus.cancelled) await _store.remove(task.id);
    } finally {
      _running.remove(task.id);
      _stopReasons.remove(task.id);
      _startNext();
    }
  }

  /// Stops an upload, or takes it out of the queue, on the user's request.
  void cancel(String id) {
    if (_task(id)?.status == UploadStatus.queued) {
      _update(id, (t) => t.copyWith(status: UploadStatus.cancelled));
      unawaited(_store.remove(id));
      return;
    }
    _stop(id, UploadStatus.cancelled);
  }

  /// Called when the app goes to the background: stops every running and
  /// waiting upload as interrupted (uploads do not continue in the
  /// background).
  void appLeft() {
    if (_openSystemScreens > 0) return;
    for (final UploadTask task in [...state]) {
      if (task.status == UploadStatus.queued) {
        _update(task.id, (t) => t.copyWith(status: UploadStatus.interrupted));
      } else if (_running.containsKey(task.id)) {
        _stop(task.id, UploadStatus.interrupted);
      } else {
        continue;
      }
      _unseenInterruptions.add(task);
    }
  }

  void _stop(String id, UploadStatus reason) {
    final CancelToken? token = _running[id];
    if (token == null) return;
    _stopReasons[id] = reason;
    token.cancel(reason.name);
  }

  /// Uploads stopped because the user left, not shown to them yet. Empties
  /// the list.
  List<UploadTask> takeUnseenInterruptions() {
    final List<UploadTask> unseen = [
      for (final t in _unseenInterruptions) _task(t.id) ?? t,
    ];
    _unseenInterruptions.clear();
    return unseen;
  }

  /// Starts a failed, cancelled or interrupted upload again, from the
  /// beginning (it waits its turn like a new one).
  Future<void> retry(String id) async {
    final UploadTask? task = _task(id);
    if (task == null || task.status.isActive || !_files.containsKey(id)) {
      return;
    }
    final UploadTask fresh = task.copyWith(
      status: UploadStatus.queued,
      sentBytes: 0,
    );
    _update(id, (_) => fresh);
    await _enqueue(fresh);
  }

  /// Removes a finished, failed or interrupted upload from the list.
  Future<void> dismiss(String id) async {
    if (_running.containsKey(id)) return;
    _files.remove(id);
    emit([...state]..removeWhere((t) => t.id == id));
    await _store.remove(id);
  }

  UploadTask? _task(String id) {
    for (final UploadTask t in state) {
      if (t.id == id) return t;
    }
    return null;
  }

  void _update(String id, UploadTask Function(UploadTask task) change) {
    if (isClosed) return;
    emit([for (final t in state) t.id == id ? change(t) : t]);
  }

  @override
  Future<void> close() {
    _lifecycle?.dispose();
    for (final CancelToken token in _running.values) {
      token.cancel('closed');
    }
    return super.close();
  }
}

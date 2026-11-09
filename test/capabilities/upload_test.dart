import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:app_upload/app_upload.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/capabilities/upload/format_bytes.dart';
import 'package:standerd_flutter_application_model/capabilities/upload/upload_interruption_notifier.dart';
import 'package:standerd_flutter_application_model/capabilities/upload/upload_task_tile.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';

import '../core/widgets/helpers.dart';

/// An uploader the test drives by hand: [progress] sends bytes, [finish]
/// and [fail] end the upload of [name] (the latest one when not given).
class ManualUploader implements FileUploader {
  final List<XFile> uploaded = [];

  /// The file names being uploaded right now, oldest first.
  final List<String> running = [];
  final Map<String, Completer<void>> _done = {};
  final Map<String, UploadProgressCallback?> _onProgress = {};

  @override
  Future<void> upload(
    XFile file, {
    required String fileName,
    required int length,
    required CancelToken cancelToken,
    UploadProgressCallback? onProgress,
  }) {
    uploaded.add(file);
    running.add(fileName);
    _onProgress[fileName] = onProgress;
    final Completer<void> done = _done[fileName] = Completer<void>();
    cancelToken.whenCancel.then((e) {
      if (!done.isCompleted) done.completeError(e);
    });
    return done.future.whenComplete(() => running.remove(fileName));
  }

  void progress(int sent, int total, [String? name]) =>
      _onProgress[name ?? running.last]?.call(sent, total);

  void finish([String? name]) => _done[name ?? running.last]!.complete();

  void fail(Object error, [String? name]) =>
      _done[name ?? running.last]!.completeError(error);
}

XFile fileOf(int bytes, {String? path}) =>
    XFile.fromData(Uint8List(bytes), path: path);

void main() {
  late ManualUploader uploader;
  late InMemoryUploadRecordStore store;
  late UploadController controller;

  UploadController newController() => UploadController(
    uploader: uploader,
    store: store,
    watchAppLifecycle: false,
  );

  setUp(() {
    uploader = ManualUploader();
    store = InMemoryUploadRecordStore();
    controller = newController();
  });

  tearDown(() => controller.close());

  UploadTask only() => controller.state.single;

  group('Several files at once', () {
    Future<void> addFiles(int count) async {
      for (int i = 1; i <= count; i++) {
        await controller.upload(fileOf(100), name: 'f$i.jpg');
      }
      await pumpEventQueue();
    }

    UploadStatus statusOf(String name) =>
        controller.state.firstWhere((t) => t.fileName == name).status;

    test('3 upload together; the rest wait, then follow in order', () async {
      await addFiles(5);
      expect(uploader.running, ['f1.jpg', 'f2.jpg', 'f3.jpg']);
      expect(statusOf('f4.jpg'), UploadStatus.queued);
      expect(statusOf('f5.jpg'), UploadStatus.queued);
      expect(store.records, hasLength(5), reason: 'waiting ones saved too');

      uploader.finish('f2.jpg');
      await pumpEventQueue();
      expect(statusOf('f2.jpg'), UploadStatus.completed);
      expect(uploader.running, ['f1.jpg', 'f3.jpg', 'f4.jpg']);

      for (final name in ['f1.jpg', 'f3.jpg', 'f4.jpg']) {
        uploader.finish(name);
      }
      await pumpEventQueue();
      expect(uploader.running, ['f5.jpg']);
      uploader.finish('f5.jpg');
      await pumpEventQueue();
      expect(
        controller.state.every((t) => t.status == UploadStatus.completed),
        isTrue,
      );
      expect(store.records, isEmpty);
    });

    test('a waiting file can be cancelled without starting', () async {
      await addFiles(4);
      final String id = controller.state
          .firstWhere((t) => t.fileName == 'f4.jpg')
          .id;
      controller.cancel(id);
      await pumpEventQueue();
      expect(statusOf('f4.jpg'), UploadStatus.cancelled);

      uploader.finish('f1.jpg');
      await pumpEventQueue();
      expect(uploader.uploaded, hasLength(3), reason: 'f4 never started');
    });

    test('leaving the app interrupts the running and the waiting', () async {
      await addFiles(5);
      controller.appLeft();
      await pumpEventQueue();
      expect(
        controller.state.every((t) => t.status == UploadStatus.interrupted),
        isTrue,
      );
      expect(uploader.uploaded, hasLength(3), reason: 'nothing new started');
      expect(controller.takeUnseenInterruptions(), hasLength(5));
    });

    test('a retry waits its turn when the slots are busy', () async {
      await addFiles(3);
      uploader.fail(StateError('down'), 'f1.jpg');
      await pumpEventQueue();
      await controller.upload(fileOf(100), name: 'f4.jpg');
      await pumpEventQueue();
      expect(uploader.running, ['f2.jpg', 'f3.jpg', 'f4.jpg']);

      final String f1 = controller.state
          .firstWhere((t) => t.fileName == 'f1.jpg')
          .id;
      await controller.retry(f1);
      expect(statusOf('f1.jpg'), UploadStatus.queued);
      uploader.finish('f2.jpg');
      await pumpEventQueue();
      expect(statusOf('f1.jpg'), UploadStatus.uploading);
    });
  });

  group('UploadController', () {
    test('shows progress, then completed; nothing left saved', () async {
      await controller.upload(fileOf(1000), name: 'report.pdf');
      await pumpEventQueue();
      expect(only().status, UploadStatus.uploading);
      expect(store.records, hasLength(1), reason: 'saved while uploading');

      uploader.progress(500, 1000);
      expect(only().percent, 50);
      expect(only().sentBytes, 500);

      uploader.finish();
      await pumpEventQueue();
      expect(only().status, UploadStatus.completed);
      expect(only().progress, 1);
      expect(store.records, isEmpty);
    });

    test('one state per percent, not one per network packet', () async {
      await controller.upload(fileOf(100000), name: 'report.pdf');
      await pumpEventQueue();
      final List<List<UploadTask>> states = [];
      final sub = controller.stream.listen(states.add);
      for (int sent = 0; sent <= 100000; sent += 100) {
        uploader.progress(sent, 100000);
      }
      await pumpEventQueue();
      await sub.cancel();
      expect(states.length, lessThanOrEqualTo(101));
    });

    test('cancel stops it as cancelled and forgets it', () async {
      final UploadTask task = await controller.upload(
        fileOf(1000),
        name: 'report.pdf',
      );
      await pumpEventQueue();
      controller.cancel(task.id);
      await pumpEventQueue();
      expect(only().status, UploadStatus.cancelled);
      expect(store.records, isEmpty);
    });

    test('leaving the app interrupts it and tells the UI once', () async {
      await controller.upload(fileOf(1000), name: 'report.pdf');
      await pumpEventQueue();
      uploader.progress(300, 1000);

      controller.appLeft();
      await pumpEventQueue();

      expect(only().status, UploadStatus.interrupted);
      expect(only().canRetry, isTrue);
      expect(store.records, hasLength(1), reason: 'kept until dismissed');
      expect(
        controller.takeUnseenInterruptions().single.fileName,
        'report.pdf',
      );
      expect(controller.takeUnseenInterruptions(), isEmpty);
    });

    test('a file picker or camera on top is not leaving the app', () async {
      await controller.upload(fileOf(1000), name: 'report.pdf');
      await pumpEventQueue();
      await controller.whileInSystemScreen(() async => controller.appLeft());
      expect(only().status, UploadStatus.uploading);
    });

    test(
      'a failure keeps the error; retry starts again and completes',
      () async {
        final UploadTask task = await controller.upload(
          fileOf(1000),
          name: 'report.pdf',
        );
        await pumpEventQueue();
        uploader.fail(const UploadStalledException(Duration(seconds: 60)));
        await pumpEventQueue();
        expect(only().status, UploadStatus.failed);
        expect(only().error, isA<UploadStalledException>());

        await controller.retry(task.id);
        await pumpEventQueue();
        expect(only().status, UploadStatus.uploading);
        expect(only().sentBytes, 0);
        expect(uploader.uploaded, hasLength(2));

        uploader.finish();
        await pumpEventQueue();
        expect(only().status, UploadStatus.completed);
      },
    );

    test('dismiss removes it from the list and the store', () async {
      final UploadTask task = await controller.upload(
        fileOf(10),
        name: 'report.pdf',
      );
      await pumpEventQueue();
      controller.appLeft();
      await pumpEventQueue();
      await controller.dismiss(task.id);
      expect(controller.state, isEmpty);
      expect(store.records, isEmpty);
    });

    test('closed mid-upload: found again on the next start', () async {
      await controller.upload(
        fileOf(1000, path: '/data/report.pdf'),
        name: 'report.pdf',
      );
      await pumpEventQueue();
      await controller.upload(fileOf(10), name: 'from-content-uri.jpg');
      await pumpEventQueue();
      // The app dies here: nothing else runs.

      final UploadController next = newController();
      addTearDown(next.close);
      await next.restore();

      expect(next.state, hasLength(2));
      expect(
        next.state.every((t) => t.status == UploadStatus.interrupted),
        isTrue,
      );
      final byName = {for (final t in next.state) t.fileName: t};
      expect(byName['report.pdf']!.canRetry, isTrue);
      // No path on disk: it has to be picked again.
      expect(byName['from-content-uri.jpg']!.canRetry, isFalse);
      expect(next.takeUnseenInterruptions(), hasLength(2));
    });
  });

  testWidgets('UploadController stops uploads when the app goes away', (
    tester,
  ) async {
    final UploadController watched = UploadController(
      uploader: uploader,
      store: store,
    );
    addTearDown(watched.close);
    await watched.upload(fileOf(1000), name: 'report.pdf');
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(
      watched.state.single.status,
      UploadStatus.uploading,
      reason: 'inactive (e.g. notification shade) is not leaving',
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(watched.state.single.status, UploadStatus.interrupted);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  group('DioFileUploader', () {
    test('streams the file as multipart, without a send timeout', () async {
      final adapter = _RecordingAdapter();
      final Dio dio = Dio(
        BaseOptions(
          baseUrl: 'https://api.test',
          sendTimeout: const Duration(seconds: 30),
        ),
      )..httpClientAdapter = adapter;
      final List<int> progress = [];

      await DioFileUploader(
        dio,
        path: '/files',
        fields: {'folder': 'docs'},
      ).upload(
        fileOf(200000),
        fileName: 'big.bin',
        length: 200000,
        cancelToken: CancelToken(),
        onProgress: (sent, total) => progress.add(sent),
      );

      final RequestOptions sent = adapter.request!;
      expect(sent.uri.toString(), 'https://api.test/files');
      expect(sent.sendTimeout, Duration.zero);
      expect(adapter.body, contains('filename="big.bin"'));
      expect(adapter.body, contains('name="folder"'));
      expect(adapter.bodyLength, greaterThan(200000));
      expect(progress.last, adapter.bodyLength);
    });

    test('no progress for stallTimeout: UploadStalledException', () async {
      final Dio dio = Dio()..httpClientAdapter = _StuckAdapter();
      await expectLater(
        DioFileUploader(
          dio,
          path: 'https://api.test/files',
          stallTimeout: const Duration(milliseconds: 50),
        ).upload(
          fileOf(10),
          fileName: 'a.bin',
          length: 10,
          cancelToken: CancelToken(),
        ),
        throwsA(isA<UploadStalledException>()),
      );
    });

    test('the caller cancelling is a cancel, not a stall', () async {
      final Dio dio = Dio()..httpClientAdapter = _StuckAdapter();
      final CancelToken token = CancelToken();
      final Future<void> upload = DioFileUploader(
        dio,
        path: 'https://api.test/files',
      ).upload(fileOf(10), fileName: 'a.bin', length: 10, cancelToken: token);
      token.cancel();
      await expectLater(
        upload,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
    });
  });

  test('formatBytes', () {
    expect(formatBytes(512), '512 B');
    expect(formatBytes(1536), '1.5 KB');
    expect(formatBytes(80 * 1024 * 1024), '80.0 MB');
  });

  group('Upload UI', () {
    setUp(() async {
      await getIt.reset();
      getIt.registerSingleton<UploadController>(controller);
    });

    tearDown(getIt.reset);

    testWidgets('waiting: says so, can be cancelled', (tester) async {
      await pumpApp(
        tester,
        const UploadTaskTile(
          task: UploadTask(
            id: '1',
            fileName: 'f4.jpg',
            totalBytes: 2048,
            status: UploadStatus.queued,
          ),
        ),
      );
      expect(find.text('Waiting to upload · 2.0 KB'), findsOneWidget);
      expect(find.byTooltip('Cancel upload'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('uploading: bar, percent, sizes and a cancel button', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const UploadTaskTile(
          task: UploadTask(
            id: '1',
            fileName: 'video.mp4',
            totalBytes: 80 * 1024 * 1024,
            sentBytes: 20 * 1024 * 1024,
          ),
        ),
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0.25);
      expect(find.text('25% · 20.0 MB of 80.0 MB'), findsOneWidget);
      expect(find.byTooltip('Cancel upload'), findsOneWidget);
    });

    testWidgets('interrupted: says why, with Retry and Dismiss', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const UploadTaskTile(
          task: UploadTask(
            id: '1',
            fileName: 'video.mp4',
            totalBytes: 100,
            status: UploadStatus.interrupted,
          ),
        ),
      );
      expect(
        find.text('Not completed: you left the app before it finished.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Dismiss'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('failed by a stall: a clear message', (tester) async {
      await pumpApp(
        tester,
        const UploadTaskTile(
          task: UploadTask(
            id: '1',
            fileName: 'a.zip',
            totalBytes: 100,
            status: UploadStatus.failed,
            error: UploadStalledException(Duration(seconds: 60)),
          ),
        ),
      );
      expect(find.textContaining('stopped making progress'), findsOneWidget);
    });

    testWidgets('coming back after leaving shows "Upload not completed"', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const UploadInterruptionNotifier(child: SizedBox()),
      );
      await controller.upload(fileOf(1000), name: 'contract.pdf');
      await tester.pump();
      controller.appLeft();
      await tester.pump();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      // Back: hidden → inactive (onShow) → resumed.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpFrames(tester);

      expect(find.text('Upload not completed'), findsOneWidget);
      expect(find.textContaining('contract.pdf'), findsOneWidget);
      // Let the toast's timer run out.
      await tester.pump(const Duration(seconds: 10));
      await pumpFrames(tester);
    });
  });
}

/// Reads the whole request body, like a real server.
class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? request;
  String body = '';
  int bodyLength = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    final List<int> bytes = [];
    await for (final chunk in requestStream!) {
      bytes.addAll(chunk);
    }
    bodyLength = bytes.length;
    body = latin1.decode(bytes);
    return ResponseBody.fromString('{}', 200);
  }

  @override
  void close({bool force = false}) {}
}

/// Never reads the body: a connection that hangs.
class _StuckAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await cancelFuture;
    throw DioException(requestOptions: options, type: DioExceptionType.cancel);
  }

  @override
  void close({bool force = false}) {}
}

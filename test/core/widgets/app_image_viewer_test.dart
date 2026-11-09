import 'dart:typed_data';

import 'package:app_upload/app_upload.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/capabilities/upload/upload_task_tile.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/widgets/image_viewer/app_image_viewer.dart';

import 'helpers.dart';

/// A valid 1×1 PNG.
final Uint8List pixel = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

void main() {
  Future<void> openViewer(WidgetTester tester, {int count = 3}) async {
    await pumpApp(
      tester,
      button(
        'Open',
        (context) => showImageViewer(
          context,
          images: [for (int i = 0; i < count; i++) MemoryImage(pixel)],
          titles: [for (int i = 1; i <= count; i++) 'photo-$i.jpg'],
          initialIndex: 1,
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  int turns(WidgetTester tester) => tester
      .widget<RotatedBox>(
        find.descendant(
          of: find.byType(PageView),
          matching: find.byType(RotatedBox),
        ),
      )
      .quarterTurns;

  double scale(WidgetTester tester) => tester
      .widget<InteractiveViewer>(find.byType(InteractiveViewer))
      .transformationController!
      .value
      .getMaxScaleOnAxis();

  testWidgets('opens at the tapped photo, with its name and position', (
    tester,
  ) async {
    await openViewer(tester);
    expect(find.text('photo-2.jpg'), findsOneWidget);
    expect(find.text('2 of 3'), findsOneWidget);
  });

  testWidgets('view only: zoom and rotate, nothing to edit', (tester) async {
    await openViewer(tester);
    expect(find.byTooltip('Rotate left'), findsOneWidget);
    expect(find.byTooltip('Rotate right'), findsOneWidget);
    expect(find.byIcon(Icons.edit), findsNothing);
    expect(find.byIcon(Icons.crop), findsNothing);
    expect(find.byIcon(Icons.delete), findsNothing);
    expect(find.byIcon(Icons.share), findsNothing);
  });

  testWidgets('rotates both ways in quarter turns', (tester) async {
    await openViewer(tester, count: 1);
    await tester.tap(find.byTooltip('Rotate right'));
    await tester.pump();
    expect(turns(tester), 1);
    await tester.tap(find.byTooltip('Rotate left'));
    await tester.tap(find.byTooltip('Rotate left'));
    await tester.pump();
    expect(turns(tester), 3);
  });

  testWidgets('double tap zooms in, again zooms out; '
      'no swiping while zoomed', (tester) async {
    await openViewer(tester, count: 1);
    final Finder photo = find.byType(InteractiveViewer);

    await tester.tap(photo);
    await tester.pump(kDoubleTapMinTime);
    await tester.tap(photo);
    await tester.pumpAndSettle();
    expect(scale(tester), closeTo(2.5, 0.01));
    expect(
      tester.widget<PageView>(find.byType(PageView)).physics,
      isA<NeverScrollableScrollPhysics>(),
    );

    await tester.tap(photo);
    await tester.pump(kDoubleTapMinTime);
    await tester.tap(photo);
    await tester.pumpAndSettle();
    expect(scale(tester), closeTo(1, 0.01));
  });

  testWidgets('swipes to the next photo', (tester) async {
    await openViewer(tester);
    await tester.fling(find.byType(PageView), const Offset(-600, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.text('photo-3.jpg'), findsOneWidget);
  });

  testWidgets('close goes back', (tester) async {
    await openViewer(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AppImageViewer), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });

  group('From the uploads', () {
    late UploadController uploads;

    setUp(() async {
      await getIt.reset();
      uploads = UploadController(
        uploader: SimulatedFileUploader(),
        store: InMemoryUploadRecordStore(),
        watchAppLifecycle: false,
      );
      getIt.registerSingleton<UploadController>(uploads);
    });

    tearDown(() async {
      await uploads.close();
      await getIt.reset();
    });

    testWidgets('tapping an uploaded photo opens it in the viewer', (
      tester,
    ) async {
      final UploadTask photo = await uploads.upload(
        XFile.fromData(pixel),
        name: 'receipt.png',
      );
      uploads.cancel(photo.id);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));

      await pumpApp(tester, UploadTaskTile(task: uploads.state.single));
      expect(find.byTooltip('View photo'), findsOneWidget);

      await tester.tap(find.text('receipt.png'));
      await tester.pumpAndSettle();
      expect(find.byType(AppImageViewer), findsOneWidget);
      expect(find.text('receipt.png'), findsWidgets);
    });

    testWidgets('other files have no preview and do not open', (tester) async {
      final UploadTask doc = await uploads.upload(
        XFile.fromData(Uint8List(10)),
        name: 'contract.pdf',
      );
      uploads.cancel(doc.id);
      await tester.pumpAndSettle(const Duration(milliseconds: 200));

      await pumpApp(tester, UploadTaskTile(task: uploads.state.single));
      expect(find.byTooltip('View photo'), findsNothing);
      await tester.tap(find.text('contract.pdf'));
      await tester.pumpAndSettle();
      expect(find.byType(AppImageViewer), findsNothing);
    });
  });

  test('isImage by extension', () {
    UploadTask named(String name) =>
        UploadTask(id: '1', fileName: name, totalBytes: 1);
    expect(named('a.JPG').isImage, isTrue);
    expect(named('scan.heic').isImage, isTrue);
    expect(named('a.pdf').isImage, isFalse);
    expect(named('noext').isImage, isFalse);
  });
}

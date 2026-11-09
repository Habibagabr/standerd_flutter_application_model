import 'dart:async';

import 'package:app_camera/app_camera.dart';
import 'package:app_location/app_location.dart';
import 'package:app_permissions/app_permissions.dart';
import 'package:app_upload/app_upload.dart' hide XFile;
import 'package:flutter/material.dart';
import 'package:standerd_flutter_application_model/capabilities/camera/camera_capability.dart';
import 'package:standerd_flutter_application_model/capabilities/location/location_tracking_card.dart';
import 'package:standerd_flutter_application_model/capabilities/location/location_tracking_cubit.dart';
import 'package:standerd_flutter_application_model/capabilities/upload/uploads_section.dart';
import 'package:standerd_flutter_application_model/capabilities/upload/xfile_image.dart';
import 'package:standerd_flutter_application_model/core/di/injection.dart';
import 'package:standerd_flutter_application_model/core/extensions/extensions.dart';
import 'package:standerd_flutter_application_model/core/permissions/permission_flow.dart';
import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

import '../demo_kit.dart';

/// Shown when an app removed a capability from capabilities.dart.
class _NotInThisApp extends StatelessWidget {
  const _NotInThisApp(this.what);

  final String what;

  @override
  Widget build(BuildContext context) => DemoSection(
    title: 'Not in this app',
    child: Text(
      '$what is not registered in lib/capabilities/capabilities.dart.',
    ),
  );
}

// ── 23. Permissions ──

class PermissionsDemo extends StatefulWidget {
  const PermissionsDemo({super.key});

  @override
  State<PermissionsDemo> createState() => _PermissionsDemoState();
}

class _PermissionsDemoState extends State<PermissionsDemo> {
  final Map<AppPermission, PermissionResult> _status = {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final PermissionService service = getIt<PermissionService>();
    for (final AppPermission p in AppPermission.values) {
      final PermissionResult result = await service.status(p);
      if (!mounted) return;
      setState(() => _status[p] = result);
    }
  }

  Future<void> _ask(AppPermission permission) async {
    await ensurePermission(
      context,
      permission,
      reason:
          'The showcase asks for "${permission.name}" to show the flow: '
          'this explanation first, then the system prompt, or Settings when '
          'it was blocked.',
    );
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Permissions',
      note: 'Tap Ask to run the same flow every feature uses.',
      child: Column(
        children: [
          for (final AppPermission p in AppPermission.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                _status[p] == PermissionResult.granted
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
              ),
              title: Text(p.name),
              subtitle: Text(_status[p]?.name ?? '…'),
              trailing: _status[p] == PermissionResult.granted
                  ? null
                  : TextButton(
                      onPressed: () => _ask(p),
                      child: const Text('Ask'),
                    ),
            ),
        ],
      ),
    );
  }
}

// ── 24. Camera ──

class CameraDemo extends StatefulWidget {
  const CameraDemo({super.key});

  @override
  State<CameraDemo> createState() => _CameraDemoState();
}

class _CameraDemoState extends State<CameraDemo> {
  final List<XFile> _photos = [];
  XFile? _video;
  String? _result;
  bool? _ok;

  CameraCapture get _camera => getIt<CameraCapture>();

  Future<bool> _allowed() => ensurePermission(
    context,
    AppPermission.camera,
    reason: 'The camera is used to take photos and videos.',
  );

  /// Takes a photo with the rear camera (the app's own takePhoto flow).
  Future<void> _rear() async {
    final XFile? photo = await takePhoto(context);
    _added(photo, 'Rear camera');
  }

  Future<void> _front() async {
    if (!await _allowed()) return;
    final XFile? photo = await _camera.takePhoto(frontCamera: true);
    _added(photo, 'Front camera');
  }

  Future<void> _record() async {
    if (!await _allowed()) return;
    final XFile? video = await _camera.recordVideo(
      maxDuration: const Duration(seconds: 15),
    );
    if (!mounted) return;
    if (video == null) {
      _say('No video recorded.');
      return;
    }
    final int bytes = await video.length();
    if (!mounted) return;
    setState(() {
      _video = video;
      _ok = true;
      _result = 'Video: ${video.name}, ${(bytes / 1024).round()} KB';
    });
  }

  Future<void> _recover() async {
    final XFile? photo = await _camera.recoverLostCapture();
    if (!mounted) return;
    if (photo == null) {
      _say(
        'Nothing to recover: Android did not close the app while the '
        'camera was open.',
      );
      return;
    }
    _added(photo, 'Recovered');
  }

  void _say(String text) => setState(() {
    _result = text;
    _ok = null;
  });

  void _added(XFile? photo, String source) {
    if (!mounted) return;
    setState(() {
      if (photo == null) {
        _result = '$source: cancelled or not allowed.';
        _ok = null;
      } else {
        _photos.insert(0, photo);
        _result = '$source: ${photo.name}';
        _ok = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<CameraCapture>()) {
      return const _NotInThisApp('The camera');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          title: 'Capture',
          note:
              'Each button asks for the camera permission first (with a '
              'reason), then opens the camera.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DemoButtons(
                children: [
                  FilledButton.icon(
                    onPressed: _rear,
                    icon: const Icon(Icons.photo_camera_rounded),
                    label: const Text('Photo'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _front,
                    icon: const Icon(Icons.camera_front_rounded),
                    label: const Text('Selfie'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _record,
                    icon: const Icon(Icons.videocam_rounded),
                    label: const Text('Video (15 s)'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _recover,
                    icon: const Icon(Icons.restore_rounded),
                    label: const Text('Recover lost photo'),
                  ),
                ],
              ),
              ResultBox(_result, ok: _ok),
              if (_video != null) InfoRow('Last video', _video!.path),
            ],
          ),
        ),
        if (_photos.isNotEmpty)
          DemoSection(
            title: 'Photos (${_photos.length})',
            note: 'Tap one to open the viewer: swipe, zoom and rotate.',
            child: SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _photos.length,
                separatorBuilder: (_, _) => const AppGap.sm(),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => showImageViewer(
                    context,
                    images: [for (final p in _photos) XFileImage(p)],
                    initialIndex: i,
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadius.control,
                    child: Image(
                      image: XFileImage(_photos[i]),
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── 25. Background location ──

class LocationDemo extends StatefulWidget {
  const LocationDemo({super.key});

  @override
  State<LocationDemo> createState() => _LocationDemoState();
}

class _LocationDemoState extends State<LocationDemo> {
  static const List<AppPermission> _permissions = [
    AppPermission.location,
    AppPermission.locationAlways,
    AppPermission.notification,
  ];

  bool? _running;
  bool? _gpsOn;
  bool? _batteryFree;
  final Map<AppPermission, PermissionResult> _granted = {};
  final List<Position> _points = [];
  StreamSubscription<Position>? _live;

  LocationTracker get _tracker => getIt<LocationTracker>();

  @override
  void initState() {
    super.initState();
    if (!getIt.isRegistered<LocationTracker>()) return;
    _live = _tracker.positions.listen((p) {
      if (!mounted) return;
      setState(() {
        _points.insert(0, p);
        if (_points.length > 10) _points.removeLast();
      });
    });
    _refresh();
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final PermissionService permissions = getIt<PermissionService>();
    final bool running = await _tracker.isRunning;
    final bool gps = await _tracker.isLocationServiceEnabled;
    final bool battery = await _tracker.isIgnoringBatteryOptimizations;
    for (final AppPermission p in _permissions) {
      _granted[p] = await permissions.status(p);
    }
    await getIt<LocationTrackingCubit>().refresh();
    if (!mounted) return;
    setState(() {
      _running = running;
      _gpsOn = gps;
      _batteryFree = battery;
    });
  }

  Future<void> _run(Future<Object?> Function() action) async {
    await action();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<LocationTrackingCubit>()) {
      return const _NotInThisApp('Background location');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          title: 'Tracking',
          note:
              'Turn it on: it asks for location, "all the time" and '
              'notifications in order, then starts a foreground service. '
              'Swipe the app away from recent apps: the notification stays '
              'and points keep being sent.',
          child: const LocationTrackingCard(),
        ),
        DemoSection(
          title: 'Phone checks',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CheckRow('Service running', ok: _running ?? false),
              CheckRow('Location (GPS) switched on', ok: _gpsOn ?? false),
              CheckRow('No battery limits', ok: _batteryFree ?? false),
              for (final AppPermission p in _permissions)
                CheckRow(
                  'Permission: ${p.name}',
                  ok: _granted[p] == PermissionResult.granted,
                  detail: _granted[p]?.name,
                ),
              AppGaps.verticalSm,
              DemoButtons(
                children: [
                  OutlinedButton(
                    onPressed: () => _run(_tracker.openLocationSettings),
                    child: const Text('Location settings'),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        _run(_tracker.requestIgnoreBatteryOptimization),
                    child: const Text('Remove battery limits'),
                  ),
                  OutlinedButton(
                    onPressed: _refresh,
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Live points',
          note:
              'The newest points while this screen is open (they are '
              'buffered and sent by the service either way).',
          child: _points.isEmpty
              ? const Text('No points yet: turn tracking on and move.')
              : Column(
                  children: [
                    for (final Position p in _points)
                      InfoRow(
                        p.timestamp.toLocal().timeText(context),
                        '${p.latitude.toStringAsFixed(5)}, '
                        '${p.longitude.toStringAsFixed(5)} '
                        '(±${p.accuracy.round()} m)',
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ── 26. File upload ──

class UploadDemo extends StatelessWidget {
  const UploadDemo({super.key});

  Future<void> _photoUpload(BuildContext context) async {
    final UploadController uploads = getIt<UploadController>();
    // The camera covers the app; that is not "leaving" it.
    final XFile? photo = await uploads.whileInSystemScreen(
      () => takePhoto(context),
    );
    if (photo != null) await uploads.upload(photo);
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<UploadController>()) {
      return const _NotInThisApp('File upload');
    }
    return DemoSection(
      title: 'Uploads',
      note:
          'Pick one or many files, or take a photo. Leave the app during '
          'an upload: when you come back it says the upload did not complete.',
      child: UploadsSection(
        actions: [
          if (getIt.isRegistered<CameraCapture>())
            OutlinedButton.icon(
              onPressed: () => _photoUpload(context),
              icon: const Icon(Icons.photo_camera_rounded),
              label: const Text('Take a photo and upload'),
            ),
        ],
      ),
    );
  }
}

// ── 27. Capabilities wiring ──

class CapabilitiesWiringDemo extends StatelessWidget {
  const CapabilitiesWiringDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Turned on in this app',
      note:
          'Each line is one register…Capability call in '
          'lib/capabilities/capabilities.dart. Remove a line (and its '
          'package) and the app no longer has it.',
      child: Column(
        children: [
          CheckRow('Camera', ok: getIt.isRegistered<CameraCapture>()),
          CheckRow(
            'Background location',
            ok: getIt.isRegistered<LocationTracker>(),
          ),
          CheckRow('File upload', ok: getIt.isRegistered<UploadController>()),
          CheckRow(
            'Permissions (core)',
            ok: getIt.isRegistered<PermissionService>(),
          ),
        ],
      ),
    );
  }
}

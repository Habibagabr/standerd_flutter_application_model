import 'package:app_upload/app_upload.dart';
import 'package:flutter/material.dart';

import '../../core/di/injection.dart';
import '../../core/extensions/localization_extension.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';

/// Around the whole app: when the user comes back after leaving in the
/// middle of an upload (or reopens the app after it was closed), a warning
/// says the upload did not complete. The upload's tile shows it too, with
/// Retry.
class UploadInterruptionNotifier extends StatefulWidget {
  const UploadInterruptionNotifier({super.key, required this.child});

  final Widget child;

  @override
  State<UploadInterruptionNotifier> createState() =>
      _UploadInterruptionNotifierState();
}

class _UploadInterruptionNotifierState
    extends State<UploadInterruptionNotifier> {
  final UploadController _uploads = getIt<UploadController>();
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onShow: _tellUser,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
    // Uploads the app was closed in the middle of.
    _uploads.restore().then((_) => _tellUser());
  }

  void _tellUser() {
    if (!mounted) return;
    final List<UploadTask> stopped = _uploads.takeUnseenInterruptions();
    if (stopped.isEmpty) return;
    // After the frame: the app is fully back on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.showWarningSnackBar(
        stopped.length == 1
            ? context.tr.uploadInterruptedMessage(stopped.single.fileName)
            : context.tr.uploadsInterruptedMessage(stopped.length),
        title: context.tr.uploadInterruptedTitle,
      );
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

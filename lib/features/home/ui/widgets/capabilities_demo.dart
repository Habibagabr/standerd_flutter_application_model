import 'package:app_upload/app_upload.dart';
import 'package:flutter/material.dart';

import '../../../../capabilities/camera/camera_capability.dart';
import '../../../../capabilities/location/location_tracking_card.dart';
import '../../../../capabilities/upload/uploads_section.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/theme/theme.dart';

/// Tries the optional capabilities: tracking, file and photo uploads.
/// Remove the parts of capabilities an app does not use.
class CapabilitiesDemo extends StatelessWidget {
  const CapabilitiesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LocationTrackingCard(),
        AppGaps.verticalLg,
        UploadsSection(
          actions: [
            OutlinedButton.icon(
              onPressed: () => _photoUpload(context),
              icon: const Icon(Icons.photo_camera_rounded),
              label: Text(context.tr.takePhotoAndUpload),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _photoUpload(BuildContext context) async {
    final UploadController uploads = getIt<UploadController>();
    // The camera covers the app; that is not "leaving" it.
    final XFile? photo = await uploads.whileInSystemScreen(
      () => takePhoto(context),
    );
    if (photo != null) await uploads.upload(photo);
  }
}

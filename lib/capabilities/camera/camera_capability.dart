import 'package:app_camera/app_camera.dart';
import 'package:app_permissions/app_permissions.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../core/di/injection.dart';
import '../../core/extensions/localization_extension.dart';
import '../../core/permissions/permission_flow.dart';

void registerCameraCapability(GetIt getIt) {
  getIt.registerLazySingleton<CameraCapture>(CameraCapture.new);
}

/// Asks for the camera permission (explaining why), then opens the camera.
/// Null when the permission was refused or the user backed out.
Future<XFile?> takePhoto(BuildContext context) async {
  final bool allowed = await ensurePermission(
    context,
    AppPermission.camera,
    reason: context.tr.cameraPermissionReason,
  );
  if (!allowed) return null;
  return getIt<CameraCapture>().takePhoto();
}

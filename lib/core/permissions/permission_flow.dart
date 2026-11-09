import 'package:app_permissions/app_permissions.dart';
import 'package:flutter/material.dart';

import '../di/injection.dart';
import '../extensions/localization_extension.dart';
import '../widgets/feedback/app_dialog.dart';

/// Makes sure the app has [permission] before a feature uses it, the same
/// way on every screen:
///
/// 1. Already allowed: true straight away.
/// 2. Not asked yet: a pop-up says why ([reason]); Continue shows the
///    system prompt.
/// 3. Blocked ("don't ask again"): a pop-up offers to open Settings.
///
/// True only when the permission is granted.
///
/// ```dart
/// if (!await ensurePermission(context, AppPermission.camera,
///     reason: context.tr.cameraPermissionReason)) return;
/// ```
Future<bool> ensurePermission(
  BuildContext context,
  AppPermission permission, {
  required String reason,
}) async {
  final PermissionService permissions = getIt<PermissionService>();

  PermissionResult result = await permissions.status(permission);
  if (result == PermissionResult.granted) return true;
  if (!context.mounted) return false;

  if (result == PermissionResult.denied) {
    final bool asked = await showAppDialog(
      context: context,
      icon: _icon(permission),
      title: context.tr.permissionNeededTitle,
      body: Text(reason),
      okText: context.tr.permissionContinue,
      cancelText: context.tr.notNow,
    );
    if (!asked) return false;
    result = await permissions.request(permission);
    if (result == PermissionResult.granted) return true;
    // Denied once more: the user said no; do not insist.
    if (result == PermissionResult.denied || !context.mounted) return false;
  }

  // Blocked: only the system settings can change it now.
  final bool openSettings = await showAppDialog(
    context: context,
    icon: _icon(permission),
    title: context.tr.permissionNeededTitle,
    body: Text(context.tr.permissionBlockedBody(reason)),
    okText: context.tr.openSettings,
    cancelText: context.tr.notNow,
  );
  if (openSettings) await permissions.openSettings();
  // The user comes back later; the caller asks again then.
  return false;
}

IconData _icon(AppPermission permission) => switch (permission) {
  AppPermission.camera => Icons.photo_camera_rounded,
  AppPermission.location ||
  AppPermission.locationAlways => Icons.location_on_rounded,
  AppPermission.notification => Icons.notifications_rounded,
};

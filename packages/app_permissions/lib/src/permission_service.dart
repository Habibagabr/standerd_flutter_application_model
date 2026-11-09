import 'package:permission_handler/permission_handler.dart';

import 'app_permission.dart';

/// Checks and asks for [AppPermission]s.
///
/// An interface so screens can be tested with a fake.
abstract interface class PermissionService {
  Future<PermissionResult> status(AppPermission permission);

  /// Shows the system prompt (or, for [AppPermission.locationAlways] on
  /// Android 11+, the system settings page) when it still can.
  Future<PermissionResult> request(AppPermission permission);

  /// Opens this app's page in the system settings.
  Future<bool> openSettings();
}

/// The real one, on top of permission_handler.
class PermissionHandlerService implements PermissionService {
  const PermissionHandlerService();

  @override
  Future<PermissionResult> status(AppPermission permission) async =>
      _result(await _of(permission).status);

  @override
  Future<PermissionResult> request(AppPermission permission) async {
    // Android asks for "all the time" only once "while in use" is granted.
    if (permission == AppPermission.locationAlways) {
      final PermissionResult whileInUse = await request(AppPermission.location);
      if (whileInUse != PermissionResult.granted) return whileInUse;
    }
    return _result(await _of(permission).request());
  }

  @override
  Future<bool> openSettings() => openAppSettings();

  static Permission _of(AppPermission permission) => switch (permission) {
    AppPermission.camera => Permission.camera,
    AppPermission.location => Permission.locationWhenInUse,
    AppPermission.locationAlways => Permission.locationAlways,
    AppPermission.notification => Permission.notification,
  };

  static PermissionResult _result(PermissionStatus status) {
    if (status.isGranted || status.isLimited) return PermissionResult.granted;
    // Restricted: blocked by parental controls / device policy.
    if (status.isPermanentlyDenied || status.isRestricted) {
      return PermissionResult.permanentlyDenied;
    }
    return PermissionResult.denied;
  }
}

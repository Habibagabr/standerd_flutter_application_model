/// Runtime permissions for the app's optional capabilities (camera,
/// location, notifications), behind one small API.
///
/// The native declarations live in the capability packages (app_camera,
/// app_location): this package only asks for what they declared.
library;

export 'src/app_permission.dart';
export 'src/permission_service.dart';

# app_permissions

Checks and asks for runtime permissions (`AppPermission.camera`,
`location`, `locationAlways`, `notification`) through one interface,
`PermissionService`.

Always included in the app. It declares **no** permissions itself: the
capability packages (`app_camera`, `app_location`) declare theirs in their
own `AndroidManifest.xml`, so an app only declares what it really uses.

The dialogs (why we need it, open settings) are in the app:
`lib/core/permissions/permission_flow.dart`.

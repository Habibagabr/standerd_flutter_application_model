# app_camera

Photos and videos from the system camera (`CameraCapture`), on top of
image_picker.

## Turn it on in an app
1. `pubspec.yaml`: `app_camera: {path: packages/app_camera}`.
   The CAMERA permission is added to the Android app automatically.
2. Keep `lib/capabilities/camera/` and its `registerCameraCapability()`
   line in `lib/capabilities/capabilities.dart`.
3. iOS only: add `NSCameraUsageDescription` (why the app uses the camera)
   to `ios/Runner/Info.plist`, and `'PERMISSION_CAMERA=1'` to the
   permission_handler macros in `ios/Podfile`.

## Turn it off
Remove the dependency, delete `lib/capabilities/camera/` and the
`registerCameraCapability()` line. The permission disappears from the app.

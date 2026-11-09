import 'package:image_picker/image_picker.dart';

/// Opens the system camera and returns what was taken, or null when the
/// user backs out.
///
/// Ask for `AppPermission.camera` first: because the app declares the
/// CAMERA permission, Android refuses to open the camera without it.
class CameraCapture {
  CameraCapture({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// [imageQuality] 0–100 and [maxWidth] shrink the photo before upload.
  Future<XFile?> takePhoto({
    int imageQuality = 85,
    double? maxWidth = 1920,
    bool frontCamera = false,
  }) => _picker.pickImage(
    source: ImageSource.camera,
    imageQuality: imageQuality,
    maxWidth: maxWidth,
    preferredCameraDevice: frontCamera ? CameraDevice.front : CameraDevice.rear,
  );

  Future<XFile?> recordVideo({Duration? maxDuration}) =>
      _picker.pickVideo(source: ImageSource.camera, maxDuration: maxDuration);

  /// Android can close the app while the camera is open (low memory). On
  /// the next start this returns the photo that was taken, so it is not
  /// lost; call it once at start-up.
  Future<XFile?> recoverLostCapture() async {
    final LostDataResponse response = await _picker.retrieveLostData();
    if (response.isEmpty) return null;
    return response.file;
  }
}

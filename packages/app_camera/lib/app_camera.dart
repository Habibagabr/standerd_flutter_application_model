/// Taking photos and videos with the system camera.
///
/// Depending on this package adds the CAMERA permission to the Android app
/// (android/src/main/AndroidManifest.xml). Remove the dependency and the
/// permission goes with it.
library;

export 'package:image_picker/image_picker.dart' show XFile;

export 'src/camera_capture.dart';

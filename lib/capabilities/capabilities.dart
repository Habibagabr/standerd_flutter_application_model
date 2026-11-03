import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';

import 'camera/camera_capability.dart';
import 'location/location_capability.dart';
import 'upload/upload_capability.dart';

/// The optional capabilities this app uses. Each one is a local package
/// (packages/app_*) plus a folder here with its screens and wiring.
///
/// To drop one from an app: delete its line below, its folder, its
/// package in pubspec.yaml, and its demo on the home screen. Its Android
/// permissions disappear with the package.
void registerCapabilities(GetIt getIt) {
  capabilityAppWrappers.clear();
  registerCameraCapability(getIt);
  registerLocationCapability(getIt);
  registerUploadCapability(getIt);
}

/// Widgets the capabilities put around the whole app (MaterialApp.builder),
/// e.g. the "upload not completed" message. Filled by the register
/// functions.
final List<TransitionBuilder> capabilityAppWrappers = [];

/// Wraps [child] in every [capabilityAppWrappers] entry.
Widget wrapWithCapabilities(BuildContext context, Widget child) =>
    capabilityAppWrappers.fold(
      child,
      (wrapped, wrapper) => wrapper(context, wrapped),
    );

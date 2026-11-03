import 'package:app_upload/app_upload.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../../core/config/env_config.dart';
import '../../core/network/api_endpoints.dart';
import '../capabilities.dart';
import 'upload_interruption_notifier.dart';

void registerUploadCapability(GetIt getIt) {
  getIt.registerLazySingleton<UploadController>(
    () => UploadController(
      uploader: _uploaderFor(getIt),
      store: SharedPrefsUploadRecordStore(),
    ),
    dispose: (controller) => controller.close(),
  );
  // Tells the user when they come back that an upload did not complete.
  capabilityAppWrappers.add(
    (context, child) => UploadInterruptionNotifier(child: child!),
  );
}

FileUploader _uploaderFor(GetIt getIt) {
  // The example base URL has no server behind it: simulate the upload in
  // debug builds so the progress UI can be tried. Set the real baseUrl in
  // config/<env>.json and this goes away by itself.
  if (kDebugMode && getIt<EnvConfig>().baseUrl.contains('example.com')) {
    return SimulatedFileUploader();
  }
  return DioFileUploader(getIt<Dio>(), path: ApiEndpoints.upload);
}

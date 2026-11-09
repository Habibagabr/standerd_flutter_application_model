package com.hts.app_camera

import io.flutter.embedding.engine.plugins.FlutterPlugin

/**
 * No native code: this plugin exists so its AndroidManifest.xml (camera permission)
 * is merged into the app only when the app depends on app_camera.
 */
class AppCameraPlugin : FlutterPlugin {
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {}

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {}
}

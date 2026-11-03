package com.hts.app_location

import io.flutter.embedding.engine.plugins.FlutterPlugin

/**
 * No native code: this plugin exists so its AndroidManifest.xml (location permissions and the tracking service)
 * is merged into the app only when the app depends on app_location.
 */
class AppLocationPlugin : FlutterPlugin {
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {}

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {}
}

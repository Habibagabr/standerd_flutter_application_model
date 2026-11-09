import com.google.firebase.crashlytics.buildtools.gradle.CrashlyticsExtension
import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.firebase.crashlytics")
}

// The env values the app was built with (--dart-define-from-file=config/<env>.json):
// Flutter passes them as base64 "key=value", comma separated.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.filter { it.isNotBlank() }
        ?.map { String(Base64.getDecoder().decode(it)) }
        ?.associate { it.substringBefore("=") to it.substringAfter("=") }
        ?: emptyMap()

// Plain http is blocked on Android 9+; allow it only for an env whose API is
// http:// (e.g. a local server). https envs stay blocked.
val usesHttpApi: Boolean = dartDefines["baseUrl"]?.startsWith("http://") == true

android {
    namespace = "com.example.standerd_flutter_application_model"
    // 37: permission_handler (app_permissions) is built against it.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.standerd_flutter_application_model"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        manifestPlaceholders["usesCleartextTraffic"] = usesHttpApi.toString()
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            // The Firebase keys come from config/<env>.json, not
            // google-services.json, so there is nothing to upload R8
            // mapping files to. Dart stack traces do not need them.
            configure<CrashlyticsExtension> { mappingFileUploadEnabled = false }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

import 'package:flutter/material.dart';

import 'demos/core_demos.dart';
import 'demos/device_demos.dart';
import 'demos/feature_demos.dart';
import 'demos/network_demos.dart';
import 'demos/ui_demos.dart';

/// The groups on the showcase home.
enum ShowcaseGroup {
  foundation('Foundation', Icons.foundation_rounded),
  network('Network and errors', Icons.cloud_sync_rounded),
  ui('Design system and widgets', Icons.palette_rounded),
  device('Device capabilities', Icons.phone_android_rounded),
  features('Features', Icons.apps_rounded);

  const ShowcaseGroup(this.title, this.icon);
  final String title;
  final IconData icon;
}

/// One module of the project, with its demo page. Numbers and names match
/// docs/Project_Modules.xlsx.
class ShowcaseModule {
  const ShowcaseModule(
    this.number,
    this.name,
    this.group,
    this.icon,
    this.summary,
    this.demo,
  );

  final int number;
  final String name;
  final ShowcaseGroup group;
  final IconData icon;
  final String summary;
  final WidgetBuilder demo;
}

final List<ShowcaseModule> showcaseModules = [
  ShowcaseModule(
    1,
    'Environment configuration',
    ShowcaseGroup.foundation,
    Icons.tune_rounded,
    'The values this build was started with, from config/<env>.json.',
    (_) => const EnvConfigDemo(),
  ),
  ShowcaseModule(
    2,
    'Dependency injection',
    ShowcaseGroup.foundation,
    Icons.hub_rounded,
    'Every service registered in get_it at startup.',
    (_) => const DependencyInjectionDemo(),
  ),
  ShowcaseModule(
    3,
    'Networking and safe API calls',
    ShowcaseGroup.network,
    Icons.cloud_done_rounded,
    'ApiClient calls that never throw: success, HTTP error, offline, bad JSON.',
    (_) => const SafeApiDemo(),
  ),
  ShowcaseModule(
    4,
    'Request cancellation',
    ShowcaseGroup.network,
    Icons.cancel_schedule_send_rounded,
    'Leave a screen during a slow request and it is cancelled.',
    (_) => const CancellationDemo(),
  ),
  ShowcaseModule(
    5,
    'Tokens and authentication interceptor',
    ShowcaseGroup.network,
    Icons.key_rounded,
    'Token strategy, stored tokens and session expiry.',
    (_) => const TokensDemo(),
  ),
  ShowcaseModule(
    6,
    'SSL pinning',
    ShowcaseGroup.network,
    Icons.lock_rounded,
    'A wrong pin blocks the connection before any data is sent.',
    (_) => const SslPinningDemo(),
  ),
  ShowcaseModule(
    7,
    'Error handling',
    ShowcaseGroup.network,
    Icons.error_outline_rounded,
    'Every error type with its translated message.',
    (_) => const ErrorHandlingDemo(),
  ),
  ShowcaseModule(
    8,
    'Global error handling and reporting',
    ShowcaseGroup.network,
    Icons.bug_report_rounded,
    'Throw framework and async errors; the global handler reports them.',
    (_) => const GlobalErrorsDemo(),
  ),
  ShowcaseModule(
    9,
    'Firebase (optional services)',
    ShowcaseGroup.foundation,
    Icons.local_fire_department_rounded,
    'Which Firebase services this env turns on and which started.',
    (_) => const FirebaseDemo(),
  ),
  ShowcaseModule(
    10,
    'Connectivity',
    ShowcaseGroup.network,
    Icons.wifi_rounded,
    'Real internet status; turn Wi-Fi off to see the offline bar.',
    (_) => const ConnectivityDemo(),
  ),
  ShowcaseModule(
    11,
    'Local cache',
    ShowcaseGroup.foundation,
    Icons.storage_rounded,
    'What the app keeps between launches.',
    (_) => const CacheDemo(),
  ),
  ShowcaseModule(
    12,
    'App settings: language and theme',
    ShowcaseGroup.foundation,
    Icons.translate_rounded,
    'Switch English / Arabic and light / dark live.',
    (_) => const SettingsDemo(),
  ),
  ShowcaseModule(
    13,
    'Theme and design tokens',
    ShowcaseGroup.ui,
    Icons.color_lens_rounded,
    'Colors, spacing, radii and text styles of the theme.',
    (_) => const ThemeTokensDemo(),
  ),
  ShowcaseModule(
    14,
    'Routing and navigation',
    ShowcaseGroup.foundation,
    Icons.alt_route_rounded,
    'Open every route of the app.',
    (_) => const RoutingDemo(),
  ),
  ShowcaseModule(
    15,
    'Localization',
    ShowcaseGroup.foundation,
    Icons.language_rounded,
    'The same strings in English and Arabic, with plurals.',
    (_) => const LocalizationDemo(),
  ),
  ShowcaseModule(
    16,
    'Utilities',
    ShowcaseGroup.foundation,
    Icons.build_rounded,
    'Validators, masking, debounce and throttle.',
    (_) => const UtilitiesDemo(),
  ),
  ShowcaseModule(
    17,
    'Date and number formatting',
    ShowcaseGroup.foundation,
    Icons.event_rounded,
    'Order dates, time ago, money and 1.2K counts.',
    (_) => const FormattingDemo(),
  ),
  ShowcaseModule(
    18,
    'Form and input widgets',
    ShowcaseGroup.ui,
    Icons.edit_note_rounded,
    'Text fields, dropdowns, switches and segmented buttons.',
    (_) => const FormWidgetsDemo(),
  ),
  ShowcaseModule(
    19,
    'Feedback widgets',
    ShowcaseGroup.ui,
    Icons.feedback_rounded,
    'Dialogs, bottom sheets and toast messages.',
    (_) => const FeedbackDemo(),
  ),
  ShowcaseModule(
    20,
    'Screen states and lists',
    ShowcaseGroup.ui,
    Icons.view_list_rounded,
    'Loading, empty and error states; a paginated list.',
    (_) => const StatesAndListsDemo(),
  ),
  ShowcaseModule(
    21,
    'Layout widgets',
    ShowcaseGroup.ui,
    Icons.dashboard_customize_rounded,
    'Gap, badge, chip and divider.',
    (_) => const LayoutWidgetsDemo(),
  ),
  ShowcaseModule(
    22,
    'Images and avatars',
    ShowcaseGroup.ui,
    Icons.image_rounded,
    'Cached network images, avatars and the image viewer.',
    (_) => const ImagesDemo(),
  ),
  ShowcaseModule(
    23,
    'Permissions',
    ShowcaseGroup.device,
    Icons.verified_user_rounded,
    'Status of each permission and the request flow.',
    (_) => const PermissionsDemo(),
  ),
  ShowcaseModule(
    24,
    'Camera',
    ShowcaseGroup.device,
    Icons.photo_camera_rounded,
    'Take a photo and view it.',
    (_) => const CameraDemo(),
  ),
  ShowcaseModule(
    25,
    'Background location',
    ShowcaseGroup.device,
    Icons.my_location_rounded,
    'Tracking that keeps going in the background.',
    (_) => const LocationDemo(),
  ),
  ShowcaseModule(
    26,
    'File upload',
    ShowcaseGroup.device,
    Icons.upload_file_rounded,
    'Pick files or take a photo and upload with progress.',
    (_) => const UploadDemo(),
  ),
  ShowcaseModule(
    27,
    'Capabilities wiring',
    ShowcaseGroup.device,
    Icons.extension_rounded,
    'Which optional capabilities this app turned on.',
    (_) => const CapabilitiesWiringDemo(),
  ),
  ShowcaseModule(
    28,
    'Authentication',
    ShowcaseGroup.features,
    Icons.person_rounded,
    'The logged-in user, roles and logout.',
    (_) => const AuthenticationDemo(),
  ),
  ShowcaseModule(
    29,
    'OTP verification',
    ShowcaseGroup.features,
    Icons.pin_rounded,
    'The code screen for each channel this env allows.',
    (_) => const OtpDemo(),
  ),
  ShowcaseModule(
    30,
    'Auth screens',
    ShowcaseGroup.features,
    Icons.login_rounded,
    'Login, sign-up, forgot password and new password.',
    (_) => const AuthScreensDemo(),
  ),
  ShowcaseModule(
    31,
    'Biometric login and app lock',
    ShowcaseGroup.features,
    Icons.fingerprint_rounded,
    'Turn biometrics on, then leave the app to see the lock.',
    (_) => const BiometricDemo(),
  ),
  ShowcaseModule(
    32,
    'Onboarding',
    ShowcaseGroup.features,
    Icons.slideshow_rounded,
    'The first-launch intro pages.',
    (_) => const OnboardingDemo(),
  ),
  ShowcaseModule(
    33,
    'Home',
    ShowcaseGroup.features,
    Icons.home_rounded,
    'The template home screen a new project starts from.',
    (_) => const TemplateHomeDemo(),
  ),
];

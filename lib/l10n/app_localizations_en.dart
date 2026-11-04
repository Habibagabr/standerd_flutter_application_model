// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Demo';

  @override
  String get home => 'Home';

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign up';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get noAccountSignup => 'Don\'t have an account? Sign up';

  @override
  String get haveAccountLogin => 'Already have an account? Login';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get logout => 'Logout';

  @override
  String helloUser(String name) {
    return 'Hello, $name';
  }

  @override
  String userRole(String role) {
    return 'Role: $role';
  }

  @override
  String get adminPanel => 'Admin panel';

  @override
  String get adminPanelBody => 'Only admins can see this card.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get onboardingTitle1 => 'Welcome';

  @override
  String get onboardingBody1 =>
      'Everything you need, together in one simple app.';

  @override
  String get onboardingTitle2 => 'Stay organized';

  @override
  String get onboardingBody2 =>
      'Keep track of your work and find it again in seconds.';

  @override
  String get onboardingTitle3 => 'Get notified';

  @override
  String get onboardingBody3 => 'Get updates the moment something changes.';

  @override
  String get country => 'Country';

  @override
  String get typeToSearch => 'Type to search';

  @override
  String get openShortSheet => 'Open short sheet';

  @override
  String get openLongSheet => 'Open long sheet';

  @override
  String get shortSheetBody =>
      'This sheet is only as tall as its content. Tap outside or drag it down to close it.';

  @override
  String get close => 'Close';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get success => 'Success';

  @override
  String get error => 'Error';

  @override
  String get warning => 'Warning';

  @override
  String get info => 'Info';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptyMessage => 'There is no data to show right now.';

  @override
  String get noResultsTitle => 'No results';

  @override
  String get noResultsMessage =>
      'Nothing matches your search. Try different words.';

  @override
  String get networkErrorTitle => 'No internet connection';

  @override
  String get networkErrorMessage => 'Check your connection and try again.';

  @override
  String get serverErrorTitle => 'Something went wrong';

  @override
  String get serverErrorMessage => 'We could not load this. Please try again.';

  @override
  String get timeoutTitle => 'Taking too long';

  @override
  String get timeoutMessage =>
      'The server did not answer in time. Please try again.';

  @override
  String get unauthorizedTitle => 'Session expired';

  @override
  String get unauthorizedMessage => 'Please log in again to continue.';

  @override
  String get showSuccess => 'Show success';

  @override
  String get showError => 'Show error';

  @override
  String get demoSuccessMessage => 'Your changes were saved.';

  @override
  String get demoErrorMessage => 'Your changes could not be saved.';

  @override
  String get openDialog => 'Open pop-up';

  @override
  String get dialogTitle => 'Save changes?';

  @override
  String get dialogBody => 'Your changes will be saved to your account.';

  @override
  String get screenStates => 'Screen states';

  @override
  String get loadMoreFailed => 'Could not load more.';

  @override
  String get fieldRequired => 'This field is required.';

  @override
  String get errorNoInternet =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorTimeout =>
      'The server is taking too long to respond. Please try again.';

  @override
  String get errorBadCertificate =>
      'The connection is not secure. Please try again later.';

  @override
  String get errorCancelled => 'The request was cancelled.';

  @override
  String get errorBadRequest =>
      'The request was not valid. Please check your data.';

  @override
  String get errorUnauthorized =>
      'Your session has ended. Please log in again.';

  @override
  String get errorInvalidCredentials => 'Wrong email or password.';

  @override
  String get errorForbidden => 'You do not have permission to do this.';

  @override
  String get errorNotFound => 'What you are looking for was not found.';

  @override
  String get errorConflict => 'This already exists.';

  @override
  String get errorValidation => 'Some of the data you entered is not valid.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get errorServer =>
      'Something went wrong on the server. Please try again later.';

  @override
  String get errorServiceUnavailable =>
      'The service is temporarily unavailable. Please try again later.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String passwordTooShort(int min) {
    return 'Password must be at least $min characters.';
  }

  @override
  String get paginatedList => 'Paginated list (pull down to refresh)';

  @override
  String itemNumber(int number) {
    return 'Item $number';
  }

  @override
  String get permissionNeededTitle => 'Permission needed';

  @override
  String get permissionContinue => 'Continue';

  @override
  String get notNow => 'Not now';

  @override
  String get openSettings => 'Open settings';

  @override
  String permissionBlockedBody(String reason) {
    return '$reason\n\nThis permission is turned off. Open Settings and allow it to continue.';
  }

  @override
  String get cameraPermissionReason =>
      'The camera is used to take the photos you upload.';

  @override
  String get locationPermissionReason =>
      'Your location is used to track your trips.';

  @override
  String get backgroundLocationPermissionReason =>
      'To keep tracking when the app is closed, choose \"Allow all the time\" on the next screen.';

  @override
  String get notificationPermissionReason =>
      'A notification shows while tracking is on, so you always know.';

  @override
  String get batteryOptimizationReason =>
      'Some phones stop tracking to save battery. Allow the app to run without battery restrictions so tracking keeps working.';

  @override
  String get locationServiceOffTitle => 'Location is off';

  @override
  String get locationServiceOffBody =>
      'Turn on your phone location (GPS) to start tracking.';

  @override
  String get locationTracking => 'Location tracking';

  @override
  String get trackingOn => 'Tracking is on';

  @override
  String get trackingOff => 'Tracking is off';

  @override
  String get trackingStartFailed => 'Tracking could not start. Try again.';

  @override
  String lastLocation(String latitude, String longitude) {
    return 'Last location: $latitude, $longitude';
  }

  @override
  String get trackingNotificationTitle => 'Tracking your location';

  @override
  String get trackingNotificationText =>
      'Your location is shared while tracking is on.';

  @override
  String get uploads => 'Uploads';

  @override
  String get uploadFile => 'Upload files';

  @override
  String get uploadWaiting => 'Waiting to upload';

  @override
  String get takePhotoAndUpload => 'Take a photo and upload';

  @override
  String uploadProgress(int percent, String sent, String total) {
    return '$percent% · $sent of $total';
  }

  @override
  String get uploadCompleted => 'Uploaded';

  @override
  String get uploadFailed => 'Upload failed';

  @override
  String get uploadCancelled => 'Upload cancelled';

  @override
  String get uploadInterrupted =>
      'Not completed: you left the app before it finished.';

  @override
  String get uploadInterruptedTitle => 'Upload not completed';

  @override
  String uploadInterruptedMessage(String name) {
    return '$name was not uploaded because you left the app. Tap Retry to upload it again.';
  }

  @override
  String uploadsInterruptedMessage(int count) {
    return '$count files were not uploaded because you left the app. Tap Retry to upload them again.';
  }

  @override
  String get uploadPickAgain => 'Pick the file again to upload it.';

  @override
  String get uploadStalled =>
      'The upload stopped making progress. Check your connection and try again.';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get cancelUpload => 'Cancel upload';

  @override
  String get noUploads => 'No uploads yet.';

  @override
  String get viewPhoto => 'View photo';

  @override
  String get rotateLeft => 'Rotate left';

  @override
  String get rotateRight => 'Rotate right';

  @override
  String imageCounter(int index, int count) {
    return '$index of $count';
  }

  @override
  String get emailOrPhone => 'Email or phone number';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get createAccount => 'Create account';

  @override
  String get phone => 'Phone';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get countryCode => 'Country code';

  @override
  String get invalidPhone => 'Enter a valid phone number.';

  @override
  String get invalidEmailOrPhone => 'Enter a valid email or phone number.';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDontMatch => 'The passwords do not match.';

  @override
  String get otpTitle => 'Enter the code';

  @override
  String otpSentSms(int length) {
    return 'We sent a $length-digit code by SMS to';
  }

  @override
  String otpSentWhatsApp(int length) {
    return 'We sent a $length-digit code by WhatsApp to';
  }

  @override
  String otpSentEmail(int length) {
    return 'We sent a $length-digit code by email to';
  }

  @override
  String get otpChannelSms => 'SMS';

  @override
  String get otpChannelWhatsApp => 'WhatsApp';

  @override
  String get otpChannelEmail => 'Email';

  @override
  String sendByInstead(String channel) {
    return 'Send by $channel instead';
  }

  @override
  String resendCodeIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String get otpResent => 'A new code was sent.';

  @override
  String get otpInvalid =>
      'The code is wrong or has expired. Check it and try again.';

  @override
  String get verify => 'Verify';

  @override
  String get change => 'Change';

  @override
  String demoOtpHint(String code) {
    return 'Demo code: $code';
  }

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordBody =>
      'Enter your account\'s email or phone number. We\'ll send you a code.';

  @override
  String get sendCodeTo => 'We will send a code to:';

  @override
  String get useAnotherContact => 'Use another email or phone number';

  @override
  String get useSavedContact => 'Use a saved email or phone number';

  @override
  String get sendCode => 'Send code';

  @override
  String get newPasswordTitle => 'Choose a new password';

  @override
  String get newPasswordBody =>
      'Your new password must be different from the old one.';

  @override
  String get newPassword => 'New password';

  @override
  String get savePassword => 'Save password';

  @override
  String get passwordChanged =>
      'Your password was changed. Log in with the new one.';

  @override
  String get biometricLogin => 'Log in with biometrics';

  @override
  String get biometricSettingTitle => 'Biometric login and app lock';

  @override
  String get biometricSettingBody =>
      'Use your fingerprint or face to log in and to open the app.';

  @override
  String get biometricPromptTitle => 'Confirm it\'s you';

  @override
  String get appLocked => 'The app is locked';

  @override
  String get appLockedBody =>
      'Use your fingerprint or face to continue where you left off.';

  @override
  String get unlock => 'Unlock';

  @override
  String get usePasswordInstead => 'Log in with your password instead';

  @override
  String get biometricChangedTitle => 'Biometrics changed';

  @override
  String get biometricChangedBody =>
      'The fingerprints or faces on this phone have changed. For your security, biometric login was turned off. Log in with your password, then turn it on again.';

  @override
  String get biometricRevoked =>
      'Biometric login is no longer valid. Log in with your password and turn it on again.';

  @override
  String get biometricNotEnrolled =>
      'Set up a fingerprint or face in your phone\'s settings first.';

  @override
  String get biometricFailed =>
      'The biometric check did not work. Try again, or use your password.';

  @override
  String get biometricTurnedOn => 'Biometric login is on.';

  @override
  String get forgotPasswordLinkBody =>
      'Enter your account\'s email or phone number. We\'ll send you a link to reset your password.';

  @override
  String get sendLinkTo => 'We will send a reset link to:';

  @override
  String get sendLink => 'Send link';

  @override
  String get usePhoneForCode =>
      'Codes are sent to phone numbers only. Enter your phone number.';

  @override
  String get useEmailForCode =>
      'Codes are sent by email only. Enter your email.';

  @override
  String get resetLinkSentTitle => 'Check your messages';

  @override
  String get resetLinkSentBody =>
      'If an account exists, we sent a link to reset your password to:';

  @override
  String get backToLogin => 'Back to login';

  @override
  String get justNow => 'Just now';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: 'a minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: 'an hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'a day ago',
    );
    return '$_temp0';
  }

  @override
  String inMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count minutes',
      one: 'in a minute',
    );
    return '$_temp0';
  }

  @override
  String inHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count hours',
      one: 'in an hour',
    );
    return '$_temp0';
  }

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in a day',
    );
    return '$_temp0';
  }
}

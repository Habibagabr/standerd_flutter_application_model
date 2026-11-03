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
  String get uploadFile => 'Upload a file';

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
}

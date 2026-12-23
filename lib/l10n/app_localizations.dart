import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Flutter Demo'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signup.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signup;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @noAccountSignup.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get noAccountSignup;

  /// No description provided for @haveAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get haveAccountLogin;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @helloUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloUser(String name);

  /// No description provided for @userRole.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String userRole(String role);

  /// No description provided for @adminPanel.
  ///
  /// In en, this message translates to:
  /// **'Admin panel'**
  String get adminPanel;

  /// No description provided for @adminPanelBody.
  ///
  /// In en, this message translates to:
  /// **'Only admins can see this card.'**
  String get adminPanelBody;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Everything you need, together in one simple app.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Stay organized'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Keep track of your work and find it again in seconds.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Get notified'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Get updates the moment something changes.'**
  String get onboardingBody3;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @emptyMessage.
  ///
  /// In en, this message translates to:
  /// **'There is no data to show right now.'**
  String get emptyMessage;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResultsTitle;

  /// No description provided for @noResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search. Try different words.'**
  String get noResultsMessage;

  /// No description provided for @networkErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get networkErrorTitle;

  /// No description provided for @networkErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get networkErrorMessage;

  /// No description provided for @serverErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get serverErrorTitle;

  /// No description provided for @serverErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'We could not load this. Please try again.'**
  String get serverErrorMessage;

  /// No description provided for @timeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Taking too long'**
  String get timeoutTitle;

  /// No description provided for @timeoutMessage.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer in time. Please try again.'**
  String get timeoutMessage;

  /// No description provided for @unauthorizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session expired'**
  String get unauthorizedTitle;

  /// No description provided for @unauthorizedMessage.
  ///
  /// In en, this message translates to:
  /// **'Please log in again to continue.'**
  String get unauthorizedMessage;

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more.'**
  String get loadMoreFailed;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fieldRequired;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorBadCertificate.
  ///
  /// In en, this message translates to:
  /// **'The connection is not secure. Please try again later.'**
  String get errorBadCertificate;

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorBadRequest.
  ///
  /// In en, this message translates to:
  /// **'The request was not valid. Please check your data.'**
  String get errorBadRequest;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please log in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'What you are looking for was not found.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This already exists.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some of the data you entered is not valid.'**
  String get errorValidation;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Please try again later.'**
  String get errorServiceUnavailable;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {min} characters.'**
  String passwordTooShort(int min);

  /// No description provided for @permissionNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission needed'**
  String get permissionNeededTitle;

  /// No description provided for @permissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get permissionContinue;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @permissionBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'{reason}\n\nThis permission is turned off. Open Settings and allow it to continue.'**
  String permissionBlockedBody(String reason);

  /// No description provided for @cameraPermissionReason.
  ///
  /// In en, this message translates to:
  /// **'The camera is used to take the photos you upload.'**
  String get cameraPermissionReason;

  /// No description provided for @locationPermissionReason.
  ///
  /// In en, this message translates to:
  /// **'Your location is used to track your trips.'**
  String get locationPermissionReason;

  /// No description provided for @backgroundLocationPermissionReason.
  ///
  /// In en, this message translates to:
  /// **'To keep tracking when the app is closed, choose \"Allow all the time\" on the next screen.'**
  String get backgroundLocationPermissionReason;

  /// No description provided for @notificationPermissionReason.
  ///
  /// In en, this message translates to:
  /// **'A notification shows while tracking is on, so you always know.'**
  String get notificationPermissionReason;

  /// No description provided for @batteryOptimizationReason.
  ///
  /// In en, this message translates to:
  /// **'Some phones stop tracking to save battery. Allow the app to run without battery restrictions so tracking keeps working.'**
  String get batteryOptimizationReason;

  /// No description provided for @locationServiceOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Location is off'**
  String get locationServiceOffTitle;

  /// No description provided for @locationServiceOffBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on your phone location (GPS) to start tracking.'**
  String get locationServiceOffBody;

  /// No description provided for @locationTracking.
  ///
  /// In en, this message translates to:
  /// **'Location tracking'**
  String get locationTracking;

  /// No description provided for @trackingOn.
  ///
  /// In en, this message translates to:
  /// **'Tracking is on'**
  String get trackingOn;

  /// No description provided for @trackingOff.
  ///
  /// In en, this message translates to:
  /// **'Tracking is off'**
  String get trackingOff;

  /// No description provided for @trackingStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Tracking could not start. Try again.'**
  String get trackingStartFailed;

  /// No description provided for @lastLocation.
  ///
  /// In en, this message translates to:
  /// **'Last location: {latitude}, {longitude}'**
  String lastLocation(String latitude, String longitude);

  /// No description provided for @trackingNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracking your location'**
  String get trackingNotificationTitle;

  /// No description provided for @trackingNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Your location is shared while tracking is on.'**
  String get trackingNotificationText;

  /// No description provided for @uploads.
  ///
  /// In en, this message translates to:
  /// **'Uploads'**
  String get uploads;

  /// No description provided for @uploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload files'**
  String get uploadFile;

  /// No description provided for @uploadWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get uploadWaiting;

  /// No description provided for @uploadProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {sent} of {total}'**
  String uploadProgress(int percent, String sent, String total);

  /// No description provided for @uploadCompleted.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploadCompleted;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get uploadFailed;

  /// No description provided for @uploadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Upload cancelled'**
  String get uploadCancelled;

  /// No description provided for @uploadInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Not completed: you left the app before it finished.'**
  String get uploadInterrupted;

  /// No description provided for @uploadInterruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload not completed'**
  String get uploadInterruptedTitle;

  /// No description provided for @uploadInterruptedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} was not uploaded because you left the app. Tap Retry to upload it again.'**
  String uploadInterruptedMessage(String name);

  /// No description provided for @uploadsInterruptedMessage.
  ///
  /// In en, this message translates to:
  /// **'{count} files were not uploaded because you left the app. Tap Retry to upload them again.'**
  String uploadsInterruptedMessage(int count);

  /// No description provided for @uploadPickAgain.
  ///
  /// In en, this message translates to:
  /// **'Pick the file again to upload it.'**
  String get uploadPickAgain;

  /// No description provided for @uploadStalled.
  ///
  /// In en, this message translates to:
  /// **'The upload stopped making progress. Check your connection and try again.'**
  String get uploadStalled;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @cancelUpload.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get cancelUpload;

  /// No description provided for @noUploads.
  ///
  /// In en, this message translates to:
  /// **'No uploads yet.'**
  String get noUploads;

  /// No description provided for @viewPhoto.
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get viewPhoto;

  /// No description provided for @rotateLeft.
  ///
  /// In en, this message translates to:
  /// **'Rotate left'**
  String get rotateLeft;

  /// No description provided for @rotateRight.
  ///
  /// In en, this message translates to:
  /// **'Rotate right'**
  String get rotateRight;

  /// No description provided for @imageCounter.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String imageCounter(int index, int count);

  /// No description provided for @emailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get emailOrPhone;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @countryCode.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get countryCode;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get invalidPhone;

  /// No description provided for @invalidEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email or phone number.'**
  String get invalidEmailOrPhone;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDontMatch;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get otpTitle;

  /// No description provided for @otpSentSms.
  ///
  /// In en, this message translates to:
  /// **'We sent a {length}-digit code by SMS to'**
  String otpSentSms(int length);

  /// No description provided for @otpSentWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'We sent a {length}-digit code by WhatsApp to'**
  String otpSentWhatsApp(int length);

  /// No description provided for @otpSentEmail.
  ///
  /// In en, this message translates to:
  /// **'We sent a {length}-digit code by email to'**
  String otpSentEmail(int length);

  /// No description provided for @otpChannelSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get otpChannelSms;

  /// No description provided for @otpChannelWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get otpChannelWhatsApp;

  /// No description provided for @otpChannelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get otpChannelEmail;

  /// No description provided for @sendByInstead.
  ///
  /// In en, this message translates to:
  /// **'Send by {channel} instead'**
  String sendByInstead(String channel);

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String resendCodeIn(String time);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @otpResent.
  ///
  /// In en, this message translates to:
  /// **'A new code was sent.'**
  String get otpResent;

  /// No description provided for @otpInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired. Check it and try again.'**
  String get otpInvalid;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @demoOtpHint.
  ///
  /// In en, this message translates to:
  /// **'Demo code: {code}'**
  String demoOtpHint(String code);

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your account\'s email or phone number. We\'ll send you a code.'**
  String get forgotPasswordBody;

  /// No description provided for @sendCodeTo.
  ///
  /// In en, this message translates to:
  /// **'We will send a code to:'**
  String get sendCodeTo;

  /// No description provided for @useAnotherContact.
  ///
  /// In en, this message translates to:
  /// **'Use another email or phone number'**
  String get useAnotherContact;

  /// No description provided for @useSavedContact.
  ///
  /// In en, this message translates to:
  /// **'Use a saved email or phone number'**
  String get useSavedContact;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @newPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Your new password must be different from the old one.'**
  String get newPasswordBody;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed. Log in with the new one.'**
  String get passwordChanged;

  /// No description provided for @biometricLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in with biometrics'**
  String get biometricLogin;

  /// No description provided for @biometricSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric login and app lock'**
  String get biometricSettingTitle;

  /// No description provided for @biometricSettingBody.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face to log in and to open the app.'**
  String get biometricSettingBody;

  /// No description provided for @biometricPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get biometricPromptTitle;

  /// No description provided for @appLocked.
  ///
  /// In en, this message translates to:
  /// **'The app is locked'**
  String get appLocked;

  /// No description provided for @appLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face to continue where you left off.'**
  String get appLockedBody;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @usePasswordInstead.
  ///
  /// In en, this message translates to:
  /// **'Log in with your password instead'**
  String get usePasswordInstead;

  /// No description provided for @biometricChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometrics changed'**
  String get biometricChangedTitle;

  /// No description provided for @biometricChangedBody.
  ///
  /// In en, this message translates to:
  /// **'The fingerprints or faces on this phone have changed. For your security, biometric login was turned off. Log in with your password, then turn it on again.'**
  String get biometricChangedBody;

  /// No description provided for @biometricRevoked.
  ///
  /// In en, this message translates to:
  /// **'Biometric login is no longer valid. Log in with your password and turn it on again.'**
  String get biometricRevoked;

  /// No description provided for @biometricNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Set up a fingerprint or face in your phone\'s settings first.'**
  String get biometricNotEnrolled;

  /// No description provided for @biometricFailed.
  ///
  /// In en, this message translates to:
  /// **'The biometric check did not work. Try again, or use your password.'**
  String get biometricFailed;

  /// No description provided for @biometricTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'Biometric login is on.'**
  String get biometricTurnedOn;

  /// No description provided for @forgotPasswordLinkBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your account\'s email or phone number. We\'ll send you a link to reset your password.'**
  String get forgotPasswordLinkBody;

  /// No description provided for @sendLinkTo.
  ///
  /// In en, this message translates to:
  /// **'We will send a reset link to:'**
  String get sendLinkTo;

  /// No description provided for @sendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendLink;

  /// No description provided for @usePhoneForCode.
  ///
  /// In en, this message translates to:
  /// **'Codes are sent to phone numbers only. Enter your phone number.'**
  String get usePhoneForCode;

  /// No description provided for @useEmailForCode.
  ///
  /// In en, this message translates to:
  /// **'Codes are sent by email only. Enter your email.'**
  String get useEmailForCode;

  /// No description provided for @resetLinkSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your messages'**
  String get resetLinkSentTitle;

  /// No description provided for @resetLinkSentBody.
  ///
  /// In en, this message translates to:
  /// **'If an account exists, we sent a link to reset your password to:'**
  String get resetLinkSentBody;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{a minute ago} other{{count} minutes ago}}'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{an hour ago} other{{count} hours ago}}'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{a day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @inMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in a minute} other{in {count} minutes}}'**
  String inMinutes(int count);

  /// No description provided for @inHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in an hour} other{in {count} hours}}'**
  String inHours(int count);

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in a day} other{in {count} days}}'**
  String inDays(int count);

  /// No description provided for @stageDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get stageDraft;

  /// No description provided for @stageNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get stageNotSynced;

  /// No description provided for @stageReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get stageReturned;

  /// No description provided for @stageInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get stageInReview;

  /// No description provided for @stageFirstWarning.
  ///
  /// In en, this message translates to:
  /// **'First warning'**
  String get stageFirstWarning;

  /// No description provided for @stageSecondWarning.
  ///
  /// In en, this message translates to:
  /// **'Second warning'**
  String get stageSecondWarning;

  /// No description provided for @stageCutOff.
  ///
  /// In en, this message translates to:
  /// **'Cut-off & meter removal'**
  String get stageCutOff;

  /// No description provided for @stageLegalAffairs.
  ///
  /// In en, this message translates to:
  /// **'Legal affairs'**
  String get stageLegalAffairs;

  /// No description provided for @stageReconciled.
  ///
  /// In en, this message translates to:
  /// **'Reconciled'**
  String get stageReconciled;

  /// No description provided for @stageRemoval.
  ///
  /// In en, this message translates to:
  /// **'Removal'**
  String get stageRemoval;

  /// No description provided for @taskAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get taskAssigned;

  /// No description provided for @taskUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get taskUnassigned;

  /// No description provided for @taskDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get taskDelivered;

  /// No description provided for @taskExecuted.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskExecuted;

  /// No description provided for @taskCutOff.
  ///
  /// In en, this message translates to:
  /// **'Cut off'**
  String get taskCutOff;

  /// No description provided for @taskRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get taskRemoved;

  /// No description provided for @taskFailed.
  ///
  /// In en, this message translates to:
  /// **'Not possible'**
  String get taskFailed;

  /// No description provided for @taskOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get taskOverdue;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get syncPending;

  /// No description provided for @syncRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get syncRejected;

  /// No description provided for @syncSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get syncSent;

  /// No description provided for @categoryEncroachment.
  ///
  /// In en, this message translates to:
  /// **'Encroachment'**
  String get categoryEncroachment;

  /// No description provided for @createEncroachment.
  ///
  /// In en, this message translates to:
  /// **'create encroachment'**
  String get createEncroachment;

  /// No description provided for @createContractViolation.
  ///
  /// In en, this message translates to:
  /// **'create Violation'**
  String get createContractViolation;

  /// No description provided for @categoryContractViolation.
  ///
  /// In en, this message translates to:
  /// **'Violation'**
  String get categoryContractViolation;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueOverdue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day late} other{{count} days late}}'**
  String dueOverdue(int count);

  /// No description provided for @dueRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String dueRemaining(int count);

  /// No description provided for @navMyViolations.
  ///
  /// In en, this message translates to:
  /// **'My violations'**
  String get navMyViolations;

  /// No description provided for @navViolations.
  ///
  /// In en, this message translates to:
  /// **'Violations'**
  String get navViolations;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get navSync;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @roleRegistrar.
  ///
  /// In en, this message translates to:
  /// **'Violations & stealth registrar'**
  String get roleRegistrar;

  /// No description provided for @roleReviewer.
  ///
  /// In en, this message translates to:
  /// **'Violations reviewer & approver'**
  String get roleReviewer;

  /// No description provided for @roleWarningDeliverer.
  ///
  /// In en, this message translates to:
  /// **'First & second warning deliverer'**
  String get roleWarningDeliverer;

  /// No description provided for @roleCutOffTeam.
  ///
  /// In en, this message translates to:
  /// **'Cut-off & meter removal team'**
  String get roleCutOffTeam;

  /// No description provided for @roleRemovalTeam.
  ///
  /// In en, this message translates to:
  /// **'Removal team'**
  String get roleRemovalTeam;

  /// No description provided for @roleInspector.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get roleInspector;

  /// No description provided for @roleBranchSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Branch supervisor'**
  String get roleBranchSupervisor;

  /// No description provided for @roleScreenTag.
  ///
  /// In en, this message translates to:
  /// **'{role} screen'**
  String roleScreenTag(String role);

  /// No description provided for @wizardStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}: {title}'**
  String wizardStep(int current, int total, String title);

  /// No description provided for @draftSavedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on device'**
  String get draftSavedOnDevice;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capturePhoto;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @signHere.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get signHere;

  /// No description provided for @clearSignature.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSignature;

  /// No description provided for @refuseSignature.
  ///
  /// In en, this message translates to:
  /// **'Refused to sign'**
  String get refuseSignature;

  /// No description provided for @geoLocation.
  ///
  /// In en, this message translates to:
  /// **'Geographic location'**
  String get geoLocation;

  /// No description provided for @geoAccuracy.
  ///
  /// In en, this message translates to:
  /// **'accuracy ± {meters} m'**
  String geoAccuracy(int meters);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Field Work App'**
  String get appName;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Violations & inspections system'**
  String get appSubtitle;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Log in with your work account'**
  String get loginWelcome;

  /// No description provided for @loginAccountsNote.
  ///
  /// In en, this message translates to:
  /// **'Accounts are created by the system administrator. If you don\'t have one, contact your supervisor.'**
  String get loginAccountsNote;

  /// No description provided for @noAppRole.
  ///
  /// In en, this message translates to:
  /// **'Your account has no role in the field app. Contact your supervisor.'**
  String get noAppRole;

  /// No description provided for @branchName.
  ///
  /// In en, this message translates to:
  /// **'{name} branch'**
  String branchName(String name);

  /// No description provided for @encroachmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Water or sewage stealth connection'**
  String get encroachmentSubtitle;

  /// No description provided for @contractViolationTitle.
  ///
  /// In en, this message translates to:
  /// **'Contract terms violation'**
  String get contractViolationTitle;

  /// No description provided for @contractViolationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meter, activity, connections and floors · 10 types'**
  String get contractViolationSubtitle;

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get pendingSync;

  /// No description provided for @returnedViolations.
  ///
  /// In en, this message translates to:
  /// **'Returned for correction'**
  String get returnedViolations;

  /// No description provided for @draftViolations.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get draftViolations;

  /// No description provided for @allMyViolations.
  ///
  /// In en, this message translates to:
  /// **'All my violations'**
  String get allMyViolations;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @registrarSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by subscription or violation number, or scan the barcode'**
  String get registrarSearchHint;

  /// No description provided for @returnReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String returnReasonLabel(String reason);

  /// No description provided for @draftStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · saved on device'**
  String draftStepLabel(int step, int total);

  /// No description provided for @subscriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Subscription {number}'**
  String subscriptionLabel(String number);

  /// No description provided for @noItems.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get noItems;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterContractViolations.
  ///
  /// In en, this message translates to:
  /// **'Violations'**
  String get filterContractViolations;

  /// No description provided for @filterDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get filterDrafts;

  /// No description provided for @filterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get filterPaid;

  /// No description provided for @kpiEncroachments.
  ///
  /// In en, this message translates to:
  /// **'Encroachments'**
  String get kpiEncroachments;

  /// No description provided for @returnedFromReview.
  ///
  /// In en, this message translates to:
  /// **'Returned from review'**
  String get returnedFromReview;

  /// No description provided for @completedViolations.
  ///
  /// In en, this message translates to:
  /// **'My completed violations'**
  String get completedViolations;

  /// No description provided for @myViolationsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your violations by number or offender name'**
  String get myViolationsSearchHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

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

  @override
  String get stageDraft => 'Draft';

  @override
  String get stageNotSynced => 'Not synced';

  @override
  String get stageReturned => 'Returned';

  @override
  String get stageInReview => 'In review';

  @override
  String get stageFirstWarning => 'First warning';

  @override
  String get stageSecondWarning => 'Second warning';

  @override
  String get stageCutOff => 'Cut-off & meter removal';

  @override
  String get stageLegalAffairs => 'Legal affairs';

  @override
  String get stageReconciled => 'Reconciled';

  @override
  String get stageRemoval => 'Removal';

  @override
  String get taskAssigned => 'Assigned';

  @override
  String get taskUnassigned => 'Unassigned';

  @override
  String get taskDelivered => 'Delivered';

  @override
  String get taskExecuted => 'Done';

  @override
  String get taskCutOff => 'Cut off';

  @override
  String get taskRemoved => 'Removed';

  @override
  String get taskFailed => 'Not possible';

  @override
  String get taskOverdue => 'Overdue';

  @override
  String get syncPending => 'Pending';

  @override
  String get syncRejected => 'Rejected';

  @override
  String get syncSent => 'Sent';

  @override
  String get categoryEncroachment => 'Encroachment';

  @override
  String get createEncroachment => 'create encroachment';

  @override
  String get createContractViolation => 'create Violation';

  @override
  String get categoryContractViolation => 'Violation';

  @override
  String get dueToday => 'Due today';

  @override
  String dueOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String dueRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get navMyViolations => 'My violations';

  @override
  String get navViolations => 'Violations';

  @override
  String get navRequests => 'Requests';

  @override
  String get navSync => 'Sync';

  @override
  String get navAccount => 'Account';

  @override
  String get roleRegistrar => 'Violations & stealth registrar';

  @override
  String get roleReviewer => 'Violations reviewer & approver';

  @override
  String get roleWarningDeliverer => 'First & second warning deliverer';

  @override
  String get roleCutOffTeam => 'Cut-off & meter removal team';

  @override
  String get roleRemovalTeam => 'Removal team';

  @override
  String get roleInspector => 'Inspector';

  @override
  String get roleBranchSupervisor => 'Branch supervisor';

  @override
  String roleScreenTag(String role) {
    return '$role screen';
  }

  @override
  String wizardStep(int current, int total, String title) {
    return 'Step $current of $total: $title';
  }

  @override
  String get draftSavedOnDevice => 'Draft saved on device';

  @override
  String get capturePhoto => 'Capture';

  @override
  String get done => 'Done';

  @override
  String get signHere => 'Sign here';

  @override
  String get clearSignature => 'Clear';

  @override
  String get refuseSignature => 'Refused to sign';

  @override
  String get geoLocation => 'Geographic location';

  @override
  String geoAccuracy(int meters) {
    return 'accuracy ± $meters m';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get appName => 'Field Work App';

  @override
  String get appSubtitle => 'Violations & inspections system';

  @override
  String get loginWelcome => 'Log in with your work account';

  @override
  String get loginAccountsNote =>
      'Accounts are created by the system administrator. If you don\'t have one, contact your supervisor.';

  @override
  String get noAppRole =>
      'Your account has no role in the field app. Contact your supervisor.';

  @override
  String branchName(String name) {
    return '$name branch';
  }

  @override
  String get encroachmentSubtitle => 'Water or sewage stealth connection';

  @override
  String get contractViolationTitle => 'Contract terms violation';

  @override
  String get contractViolationSubtitle =>
      'Meter, activity, connections and floors · 10 types';

  @override
  String get pendingSync => 'Waiting to sync';

  @override
  String get returnedViolations => 'Returned for correction';

  @override
  String get draftViolations => 'Drafts';

  @override
  String get allMyViolations => 'All my violations';

  @override
  String get viewAll => 'View all';

  @override
  String get registrarSearchHint =>
      'Search by subscription or violation number, or scan the barcode';

  @override
  String returnReasonLabel(String reason) {
    return 'Reason: $reason';
  }

  @override
  String draftStepLabel(int step, int total) {
    return 'Step $step of $total · saved on device';
  }

  @override
  String subscriptionLabel(String number) {
    return 'Subscription $number';
  }

  @override
  String get noItems => 'Nothing here';

  @override
  String get filterAll => 'All';

  @override
  String get filterContractViolations => 'Violations';

  @override
  String get filterDrafts => 'Drafts';

  @override
  String get filterPaid => 'Paid';

  @override
  String get kpiEncroachments => 'Encroachments';

  @override
  String get returnedFromReview => 'Returned from review';

  @override
  String get completedViolations => 'My completed violations';

  @override
  String get myViolationsSearchHint =>
      'Search your violations by number or offender name';

  @override
  String get fieldSubService => 'Sub-service';

  @override
  String get fieldViolationType => 'Violation type';

  @override
  String get fieldWaterReference => 'Water violation or subscription number';

  @override
  String get fieldWaterReferenceHint =>
      'Or choose \"another water source\" below';

  @override
  String get fieldHasOtherWaterSource =>
      'Is there another water source? (hand pump)';

  @override
  String get fieldWaterConnectionDiameter => 'Water connection diameter';

  @override
  String get fieldSector => 'Sector';

  @override
  String get fieldSectorHint => 'From your permissions';

  @override
  String get fieldBranch => 'Branch';

  @override
  String get fieldBranchHint => 'Depends on the sector';

  @override
  String get fieldGroup => 'Group';

  @override
  String get fieldArea => 'Area';

  @override
  String get fieldAreaHint => 'Depends on the group';

  @override
  String get fieldNearestRoute => 'Nearest route';

  @override
  String get fieldNearestRouteHint => 'When needed';

  @override
  String get fieldResidentialBlock => 'Residential block';

  @override
  String get fieldResidentialBlockHint => 'Depends on the area';

  @override
  String get fieldStreet => 'Street';

  @override
  String get fieldStreetHint => 'Depends on the block';

  @override
  String get fieldBuilding => 'Building';

  @override
  String get fieldBuildingHint => 'Depends on the street';

  @override
  String get fieldGeoLocation => 'Location';

  @override
  String get fieldCustomerType => 'Customer type';

  @override
  String get fieldSubscriptionNumber => 'Subscription number';

  @override
  String get fieldSubscriptionNumberHint =>
      'Brings the subscriber name, address and activity from billing';

  @override
  String get fieldOffenderName => 'Offender full name (4 parts)';

  @override
  String get fieldOffenderNameHint => 'For water stealth: at least 15 letters';

  @override
  String get fieldFacilityName => 'Owner / facility name';

  @override
  String get fieldAddress => 'Address';

  @override
  String get fieldMeterStatus => 'Meter status';

  @override
  String get fieldSubscriberName => 'Subscriber name';

  @override
  String get fieldSubscriberNameHint =>
      'Filled from billing when you enter the subscription number';

  @override
  String get fieldBeneficiaryName => 'Beneficiary (actual offender)';

  @override
  String get fieldIdentityType => 'ID type';

  @override
  String get fieldNationalId => 'National ID';

  @override
  String get fieldNationalIdHint =>
      'Exactly 14 digits. The record cannot be completed without it';

  @override
  String get fieldPhone => 'Phone number';

  @override
  String get fieldNeedsNationalIdInquiry => 'Needs a national ID inquiry?';

  @override
  String get fieldIsInstallment => 'Paid in installments?';

  @override
  String get fieldMainActivity => 'Main activity';

  @override
  String get fieldSubActivity => 'Sub-activity';

  @override
  String get fieldSubActivityHint => 'Depends on the main activity';

  @override
  String get fieldToActivity => 'To activity';

  @override
  String get fieldConsumptionType => 'Consumption type';

  @override
  String get fieldConsumptionTypeHint =>
      'Required when the activity is not residential';

  @override
  String get fieldConnectionDiameter => 'Connection diameter';

  @override
  String get fieldMainLineDiameter => 'Main line diameter';

  @override
  String get fieldToDiameter => 'To diameter';

  @override
  String get fieldModificationStatus => 'Modification status';

  @override
  String get fieldMeterReading => 'Meter reading';

  @override
  String get fieldBuildingDescription => 'Building description';

  @override
  String get fieldFloorsCount => 'Number of floors';

  @override
  String get fieldUnitArea => 'Area (m²)';

  @override
  String get fieldViolatingFloor => 'Violating floor';

  @override
  String get fieldFromFloor => 'From floor';

  @override
  String get fieldToFloor => 'To floor';

  @override
  String get fieldFromHouse => 'From house';

  @override
  String get fieldToHouse => 'To house';

  @override
  String get fieldConsumptionDeductionReason => 'Consumption deduction reason';

  @override
  String get fieldDeductionSubscriptionNumber =>
      'Meter unit subscription number';

  @override
  String get fieldDeductionSubscriptionNumberHint =>
      'With the \"meter unit exists\" reason';

  @override
  String get fieldWaterUsageStartDate => 'Water usage start date';

  @override
  String get fieldWaterUsageStartDateHint =>
      'Must be within the last 36 months';

  @override
  String get fieldConnectionRemovalDate => 'Connection removal date';

  @override
  String get fieldCollectorName => 'Collector name';

  @override
  String get fieldSewageServiceStatus => 'Sewage service in the area';

  @override
  String get fieldBuildingsCalculatedBefore =>
      'Were buildings calculated before?';

  @override
  String get fieldCalculateSewageConsumption => 'Calculate sewage consumption?';

  @override
  String get fieldConstructionLines => 'Construction equation';

  @override
  String get fieldConstructionLinesHint =>
      'Optional. One line per floor or part of the building';

  @override
  String get fieldIsCut => 'Violation status';

  @override
  String get fieldNoCutReason => 'Reason for not cutting';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get fieldPhotos => 'Violation photos';

  @override
  String get fieldPhotosHint => 'At least one photo';

  @override
  String get fieldDocuments => 'Documents required for this type';

  @override
  String get fieldDiscovererName => 'Discovered by';

  @override
  String get fieldDiscovererNameHint => 'The current user, automatically';

  @override
  String get fieldEditor => 'Recorded by';

  @override
  String get fieldEditorHint => 'Branch recorders (judicial officer)';

  @override
  String get fieldPayerCategory => 'Payer body category';

  @override
  String get fieldPayer => 'Payer (body)';

  @override
  String get fieldPayerHint => 'Depends on the category';

  @override
  String get fieldSignature => 'Offender / receiver signature';

  @override
  String get stepType => 'Type';

  @override
  String get stepLocation => 'Location';

  @override
  String get stepOffender => 'Offender';

  @override
  String get stepBuilding => 'Building and connection';

  @override
  String get stepConstructions => 'Construction equation';

  @override
  String get stepDescription => 'Violation description';

  @override
  String get stepMedia => 'Photos and documents';

  @override
  String get stepDiscoverer => 'Discoverer and recorder';

  @override
  String get stepReview => 'Review and send';

  @override
  String get violationTypeWaterStealth => 'Water stealth connection';

  @override
  String get violationTypeActivityChange => 'Contract terms: activity change';

  @override
  String get violationTypeMeterTampering => 'Meter tampering';

  @override
  String get violationTypeMeterRemoval => 'Meter removal';

  @override
  String get violationTypeWaterConnectionChange =>
      'Water connection change without procedures';

  @override
  String get violationTypeNeighborHouse => 'Contract terms: neighbor house';

  @override
  String get violationTypeExtraFloor => 'Contract terms: extra floor';

  @override
  String get violationTypeWaterSpraying => 'Water spraying';

  @override
  String get violationTypeSewageStealth => 'Sewage stealth connection';

  @override
  String get violationTypeSewageConnectionChange =>
      'Sewage connection change without procedures';

  @override
  String get violationTypeSewageContractTerms => 'Sewage contract terms';

  @override
  String get violationTypeMeterRelocation => 'Meter relocation';

  @override
  String get errorNationalIdLength => 'The national ID must be 14 digits.';

  @override
  String get errorNameNotQuadruple => 'Enter the four-part name.';

  @override
  String get errorNameTooShort =>
      'For water stealth the name must be at least 15 letters.';

  @override
  String get errorInvalidPhone =>
      'The phone must start with 01 and have 11 digits.';

  @override
  String get errorStartDateTooOld =>
      'The date must be within the last 36 months.';

  @override
  String get errorStartDateInFuture => 'The date cannot be in the future.';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get isCutYes => 'Cut';

  @override
  String get isCutNo => 'Not cut';

  @override
  String get previous => 'Previous';

  @override
  String get sendViolation => 'Send';

  @override
  String get chooseOption => 'Choose';

  @override
  String get recordEncroachmentTitle => 'Record an encroachment';

  @override
  String get recordContractViolationTitle => 'Record a contract violation';

  @override
  String get fieldSubscriptionNumberPlaceholder => 'Subscription number';

  @override
  String get fieldOffenderNamePlaceholder => 'Four-part name';

  @override
  String get fieldNationalIdPlaceholder => '14 digits';

  @override
  String get fieldPhonePlaceholder => '01xxxxxxxxx';

  @override
  String get fieldNearestRoutePlaceholder =>
      'Example: after [name] mosque on [name] street';

  @override
  String get fieldNotesPlaceholder => 'Describe the violation as found on site';

  @override
  String get fieldDatePlaceholder => 'dd/mm/yyyy';

  @override
  String get fieldViolationTypeEncroachment => 'Stealth type';

  @override
  String get violationTypeWaterStealthDescription =>
      'Stealth connection on the water network';

  @override
  String get violationTypeSewageStealthDescription =>
      'Stealth connection on the sewage network';

  @override
  String get sectionSewageEncroachment => 'If it is a sewage stealth';

  @override
  String get sectionSewageContract => 'If the violation is on sewage';

  @override
  String get sectionBeneficiary => 'Beneficiary and subscriber';

  @override
  String get sectionActivity => 'Activity';

  @override
  String get sectionConnection => 'Connection and meter';

  @override
  String get sectionBuilding => 'Building';

  @override
  String get sectionConsumption => 'Consumption and calculation';
}

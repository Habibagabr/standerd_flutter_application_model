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
  String get paginatedList => 'Paginated list (pull down to refresh)';

  @override
  String itemNumber(int number) {
    return 'Item $number';
  }
}

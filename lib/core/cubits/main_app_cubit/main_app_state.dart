import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// App-wide settings: the selected language and light/dark theme.
@immutable
class MainAppState {
  const MainAppState({this.languageCode = 'en', this.isDarkMode = false});

  final String languageCode;
  final bool isDarkMode;

  Locale get locale => Locale(languageCode);

  /// The app's whole theme for the selected mode.
  ThemeData get theme => isDarkMode ? darkTheme : lightTheme;

  bool get isArabic => languageCode == 'ar';

  MainAppState copyWith({String? languageCode, bool? isDarkMode}) {
    return MainAppState(
      languageCode: languageCode ?? this.languageCode,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MainAppState &&
      other.languageCode == languageCode &&
      other.isDarkMode == isDarkMode;

  @override
  int get hashCode => Object.hash(languageCode, isDarkMode);
}

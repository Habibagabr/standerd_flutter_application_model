import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cache/cache_helper.dart';
import 'main_app_state.dart';

class MainAppCubit extends Cubit<MainAppState> {
  MainAppCubit()
    : super(
        MainAppState(
          languageCode: CacheHelper.getLanguageCode() ?? 'en',
          isDarkMode: CacheHelper.getIsDarkMode() ?? false,
        ),
      );

  Future<void> changeLanguage(String languageCode) async {
    if (languageCode == state.languageCode) return;
    emit(state.copyWith(languageCode: languageCode));
    await CacheHelper.setLanguageCode(languageCode);
  }

  Future<void> toggleLanguage() => changeLanguage(state.isArabic ? 'en' : 'ar');

  Future<void> setDarkMode(bool isDark) async {
    if (isDark == state.isDarkMode) return;
    emit(state.copyWith(isDarkMode: isDark));
    await CacheHelper.setIsDarkMode(isDark);
  }

  Future<void> toggleTheme() => setDarkMode(!state.isDarkMode);
}

import 'package:flutter/material.dart';

import 'colors/colors.dart';
import 'dimens/dimens.dart';
import 'text/text.dart';

/// Material's ColorScheme, built from the same palette, so stock Material
/// widgets and code that still reads context.scheme stay in sync.
ColorScheme _lightScheme() {
  return const ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.red,
    onPrimary: AppPalette.white,
    primaryContainer: AppPalette.redPale,
    onPrimaryContainer: AppPalette.redDarkest,
    secondary: AppPalette.greyDark,
    onSecondary: AppPalette.white,
    secondaryContainer: AppPalette.grey250,
    onSecondaryContainer: AppPalette.nearBlack,
    tertiary: AppPalette.redDark,
    onTertiary: AppPalette.white,
    tertiaryContainer: AppPalette.redPale,
    onTertiaryContainer: AppPalette.redDarkest,
    error: AppPalette.errorRed,
    onError: AppPalette.white,
    errorContainer: AppPalette.errorRedPale,
    onErrorContainer: AppPalette.errorRedDarkest,
    surface: AppPalette.white,
    onSurface: AppPalette.charcoal,
    onSurfaceVariant: AppPalette.greyText,
    surfaceDim: AppPalette.grey350,
    surfaceBright: AppPalette.white,
    surfaceContainerLowest: AppPalette.white,
    surfaceContainerLow: AppPalette.white,
    surfaceContainer: AppPalette.grey150,
    surfaceContainerHigh: AppPalette.grey200,
    surfaceContainerHighest: AppPalette.grey300,
    outline: AppPalette.grey500,
    outlineVariant: AppPalette.grey400,
    shadow: AppPalette.black,
    scrim: AppPalette.black,
    inverseSurface: AppPalette.charcoal,
    onInverseSurface: AppPalette.grey50,
    inversePrimary: AppPalette.salmon,
    surfaceTint: AppPalette.transparent,
  );
}

ColorScheme _darkScheme() {
  return const ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.red,
    onPrimary: AppPalette.white,
    primaryContainer: AppPalette.redDeep,
    onPrimaryContainer: AppPalette.pink,
    secondary: AppPalette.greySilver,
    onSecondary: AppPalette.nearBlack,
    secondaryContainer: AppPalette.grey850,
    onSecondaryContainer: AppPalette.greyLight,
    tertiary: AppPalette.redMuted,
    onTertiary: AppPalette.white,
    tertiaryContainer: AppPalette.redDeep,
    onTertiaryContainer: AppPalette.pink,
    error: AppPalette.errorRedSoft,
    onError: AppPalette.nearBlack3,
    errorContainer: AppPalette.errorRedDeep,
    onErrorContainer: AppPalette.pink,
    surface: AppPalette.charcoalDark,
    onSurface: AppPalette.greyLight,
    onSurfaceVariant: AppPalette.greyMedium,
    surfaceDim: AppPalette.nearBlack3,
    surfaceBright: AppPalette.grey900,
    surfaceContainerLowest: AppPalette.nearBlack2,
    surfaceContainerLow: AppPalette.grey950,
    surfaceContainer: AppPalette.grey925,
    surfaceContainerHigh: AppPalette.grey900,
    surfaceContainerHighest: AppPalette.grey800,
    outline: AppPalette.greySteel,
    outlineVariant: AppPalette.grey750,
    shadow: AppPalette.black,
    scrim: AppPalette.black,
    inverseSurface: AppPalette.greyLight,
    onInverseSurface: AppPalette.charcoalDark,
    inversePrimary: AppPalette.red,
    surfaceTint: AppPalette.transparent,
  );
}

ThemeData buildTheme(ColorScheme scheme, AppThemeColors c) {
  OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
    borderSide: BorderSide(color: color, width: width),
    borderRadius: AppRadius.control,
  );

  final RoundedRectangleBorder controlShape = RoundedRectangleBorder(
    borderRadius: AppRadius.control,
  );

  final InputDecorationTheme inputTheme = InputDecorationTheme(
    filled: true,
    fillColor: c.inputFillColor,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: 12,
    ),
    hintStyle: AppTextStyles.bodySmall(color: c.hintText),
    labelStyle: AppTextStyles.bodySmall(color: c.hintText),
    floatingLabelStyle: AppTextStyles.bodySmall(color: c.buttonColor),
    prefixIconColor: c.iconColor,
    suffixIconColor: c.iconColor,
    border: outline(c.borderColor, AppSizes.borderThin),
    enabledBorder: outline(c.borderColor, AppSizes.borderThin),
    focusedBorder: outline(c.buttonColor, AppSizes.borderThick),
    errorBorder: outline(c.error, AppSizes.borderThin),
    focusedErrorBorder: outline(c.error, AppSizes.borderThick),
    disabledBorder: outline(c.dividerColor, AppSizes.borderThin),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: scheme.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    canvasColor: c.background,
    cardColor: c.cardColor,
    dividerColor: c.dividerColor,
    hintColor: c.hintText,
    extensions: <ThemeExtension<dynamic>>[c],

    // ── Text ──
    textTheme: buildTextTheme(c),

    // ── App bar ──
    appBarTheme: AppBarTheme(
      backgroundColor: c.appBarColor,
      foregroundColor: c.textOnAppBar,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: c.textOnAppBar),
      actionsIconTheme: IconThemeData(color: c.textOnAppBar),
      titleTextStyle: AppTextStyles.bodyMedium(
        color: c.textOnAppBar,
        weight: AppFontWeights.semiBold,
      ),
    ),

    // ── Card ──
    cardTheme: CardThemeData(
      color: c.cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: c.dividerColor),
      ),
    ),

    // ── List tile ──
    listTileTheme: ListTileThemeData(
      tileColor: c.tileColor,
      textColor: c.textOnCard,
      iconColor: c.iconColor,
      shape: controlShape,
    ),

    // ── Divider / icons ──
    dividerTheme: DividerThemeData(
      color: c.dividerColor,
      thickness: AppSizes.divider,
    ),
    iconTheme: IconThemeData(color: c.iconColor),

    // ── Buttons ──
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.buttonColor,
        foregroundColor: c.textOnButton,
        iconColor: c.iconOnButton,
        disabledBackgroundColor: c.buttonDisabledColor,
        disabledForegroundColor: c.textOnButtonDisabled,
        elevation: 0,
        shape: controlShape,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.buttonColor,
        foregroundColor: c.textOnButton,
        iconColor: c.iconOnButton,
        disabledBackgroundColor: c.buttonDisabledColor,
        disabledForegroundColor: c.textOnButtonDisabled,
        shape: controlShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.buttonColor,
        side: BorderSide(color: c.buttonColor),
        shape: controlShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: c.buttonColor),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.buttonColor,
      foregroundColor: c.iconOnButton,
    ),

    // ── Inputs ──
    inputDecorationTheme: inputTheme,

    // ── Chips ──
    chipTheme: ChipThemeData(
      backgroundColor: c.chipColor,
      selectedColor: c.chipSelectedColor,
      disabledColor: c.buttonDisabledColor,
      labelStyle: AppTextStyles.bodySmall(color: c.textOnChip),
      secondaryLabelStyle: AppTextStyles.bodySmall(color: c.textOnChipSelected),
      checkmarkColor: c.textOnChipSelected,
      side: BorderSide(color: c.dividerColor),
      shape: controlShape,
    ),

    // ── Dialog / bottom sheet / snack bar ──
    dialogTheme: DialogThemeData(
      backgroundColor: c.dialogColor,
      titleTextStyle: AppTextStyles.bodyLarge(
        color: c.textOnCard,
        weight: AppFontWeights.semiBold,
      ),
      contentTextStyle: AppTextStyles.bodyMedium(color: c.textOnCard),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.bottomSheetColor,
      modalBackgroundColor: c.bottomSheetColor,
      dragHandleColor: c.borderColor,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.textOnBackground,
      contentTextStyle: AppTextStyles.bodyMedium(color: c.background),
      actionTextColor: c.buttonColor,
      behavior: SnackBarBehavior.floating,
      shape: controlShape,
    ),

    // ── Checkbox / radio / switch ──
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.checkboxColor
            : AppPalette.transparent,
      ),
      checkColor: WidgetStatePropertyAll(c.checkColor),
      side: BorderSide(color: c.borderColor, width: AppSizes.borderThick),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.checkboxColor
            : c.borderColor,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.switchThumbOn
            : c.switchThumbOff,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.switchTrackOn
            : c.switchTrackOff,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(AppPalette.transparent),
    ),

    // ── Progress / text selection ──
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.progressColor),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.cursorColor,
      selectionHandleColor: c.cursorColor,
      selectionColor: c.cursorColor.withValues(alpha: 0.28),
    ),

    // ── Tabs / bottom navigation ──
    tabBarTheme: TabBarThemeData(
      labelColor: c.buttonColor,
      unselectedLabelColor: c.textSecondary,
      indicatorColor: c.buttonColor,
      dividerColor: c.dividerColor,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: c.cardColor,
      selectedItemColor: c.buttonColor,
      unselectedItemColor: c.textSecondary,
    ),

    // ── Dropdown & popup menus ──
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: AppTextStyles.bodyMedium(color: c.textOnDropdown),
      inputDecorationTheme: inputTheme,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.dropdownColor),
        surfaceTintColor: const WidgetStatePropertyAll(AppPalette.transparent),
        elevation: const WidgetStatePropertyAll(AppSizes.menuElevation),
        shape: WidgetStatePropertyAll(controlShape),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(c.textOnDropdown),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.hovered)
              ? c.dropdownSelectedColor
              : c.dropdownColor,
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.dropdownColor,
      surfaceTintColor: AppPalette.transparent,
      textStyle: AppTextStyles.bodyMedium(color: c.textOnDropdown),
      shape: controlShape,
    ),

    // ── Search bar ──
    searchBarTheme: SearchBarThemeData(
      backgroundColor: WidgetStatePropertyAll(c.inputFillColor),
      textStyle: WidgetStatePropertyAll(
        AppTextStyles.bodyMedium(color: c.textOnCard),
      ),
      hintStyle: WidgetStatePropertyAll(
        AppTextStyles.bodySmall(color: c.hintText),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          side: BorderSide(color: c.borderColor),
          borderRadius: AppRadius.search,
        ),
      ),
    ),

    // ── Date picker ──
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.pickerBackground,
      surfaceTintColor: AppPalette.transparent,
      headerBackgroundColor: c.pickerHeaderColor,
      headerForegroundColor: c.textOnPickerHeader,
      dividerColor: c.dividerColor,
      weekdayStyle: AppTextStyles.bodySmall(color: c.textSecondary),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return c.textOnPickerSelected;
        }
        if (states.contains(WidgetState.disabled)) {
          return c.textOnPicker.withValues(alpha: 0.38);
        }
        return c.textOnPicker;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.pickerSelectedColor
            : AppPalette.transparent,
      ),
      todayForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.textOnPickerSelected
            : c.pickerTodayColor,
      ),
      todayBackgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.pickerSelectedColor
            : AppPalette.transparent,
      ),
      todayBorder: BorderSide(color: c.pickerTodayColor),
      yearForegroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.textOnPickerSelected
            : c.textOnPicker,
      ),
      yearBackgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.pickerSelectedColor
            : AppPalette.transparent,
      ),
      rangeSelectionBackgroundColor: c.dropdownSelectedColor,
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: c.buttonColor),
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: c.buttonColor),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    ),

    // ── Time picker ──
    timePickerTheme: TimePickerThemeData(
      backgroundColor: c.pickerBackground,
      dialBackgroundColor: c.pickerDialColor,
      dialHandColor: c.pickerDialHandColor,
      dialTextColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.textOnPickerSelected
            : c.textOnPicker,
      ),
      hourMinuteColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.pickerSelectedColor
            : c.pickerHourMinuteColor,
      ),
      hourMinuteTextColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.textOnPickerSelected
            : c.textOnPickerHourMinute,
      ),
      dayPeriodColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.pickerSelectedColor
            : AppPalette.transparent,
      ),
      dayPeriodTextColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.textOnPickerSelected
            : c.textOnPicker,
      ),
      dayPeriodBorderSide: BorderSide(color: c.borderColor),
      entryModeIconColor: c.iconColor,
      helpTextStyle: AppTextStyles.bodySmall(color: c.textSecondary),
      inputDecorationTheme: inputTheme,
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: c.buttonColor),
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: c.buttonColor),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
    ),
  );
}

final ThemeData lightTheme = buildTheme(_lightScheme(), AppThemeColors.light);
final ThemeData darkTheme = buildTheme(_darkScheme(), AppThemeColors.dark);

import 'package:flutter/material.dart';

import 'app_palette.dart';

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    // Backgrounds
    required this.background,
    required this.cardColor,
    required this.tileColor,
    required this.appBarColor,
    required this.bottomSheetColor,
    required this.dialogColor,
    required this.inputFillColor,
    // Text
    required this.textOnBackground,
    required this.textOnCard,
    required this.textOnButton,
    required this.textOnAppBar,
    required this.textSecondary,
    required this.hintText,
    // Buttons
    required this.buttonColor,
    required this.buttonDisabledColor,
    required this.textOnButtonDisabled,
    // Icons
    required this.iconColor,
    required this.iconOnButton,
    // Lines
    required this.borderColor,
    required this.dividerColor,
    // Status
    required this.success,
    required this.warning,
    required this.info,
    required this.error,
    // Misc
    required this.starColor,
    required this.shimmerBase,
    required this.shimmerHighlight,
    // Dropdown / popup menus
    required this.dropdownColor,
    required this.textOnDropdown,
    required this.dropdownSelectedColor,
    // Date & time pickers
    required this.pickerBackground,
    required this.pickerHeaderColor,
    required this.textOnPickerHeader,
    required this.textOnPicker,
    required this.pickerSelectedColor,
    required this.textOnPickerSelected,
    required this.pickerTodayColor,
    required this.pickerDialColor,
    required this.pickerDialHandColor,
    required this.pickerHourMinuteColor,
    required this.textOnPickerHourMinute,
    // Chips
    required this.chipColor,
    required this.chipSelectedColor,
    required this.textOnChip,
    required this.textOnChipSelected,
    // Switch / checkbox / progress / cursor
    required this.switchThumbOn,
    required this.switchThumbOff,
    required this.switchTrackOn,
    required this.switchTrackOff,
    required this.checkboxColor,
    required this.checkColor,
    required this.progressColor,
    required this.cursorColor,
  });

  // Backgrounds
  final Color background;
  final Color cardColor;
  final Color tileColor;
  final Color appBarColor;
  final Color bottomSheetColor;
  final Color dialogColor;
  final Color inputFillColor;

  // Text
  final Color textOnBackground;
  final Color textOnCard;
  final Color textOnButton;
  final Color textOnAppBar;
  final Color textSecondary;
  final Color hintText;

  // Buttons
  final Color buttonColor;
  final Color buttonDisabledColor;
  final Color textOnButtonDisabled;

  // Icons
  final Color iconColor;
  final Color iconOnButton;

  // Lines
  final Color borderColor;
  final Color dividerColor;

  // Status
  final Color success;
  final Color warning;
  final Color info;
  final Color error;

  // Misc
  final Color starColor;
  final Color shimmerBase;
  final Color shimmerHighlight;

  // Dropdown / popup menus
  final Color dropdownColor;
  final Color textOnDropdown;
  final Color dropdownSelectedColor;

  // Date & time pickers
  final Color pickerBackground;
  final Color pickerHeaderColor;
  final Color textOnPickerHeader;
  final Color textOnPicker;
  final Color pickerSelectedColor;
  final Color textOnPickerSelected;
  final Color pickerTodayColor;
  final Color pickerDialColor;
  final Color pickerDialHandColor;
  final Color pickerHourMinuteColor;
  final Color textOnPickerHourMinute;

  // Chips
  final Color chipColor;
  final Color chipSelectedColor;
  final Color textOnChip;
  final Color textOnChipSelected;

  // Switch / checkbox / progress / cursor
  final Color switchThumbOn;
  final Color switchThumbOff;
  final Color switchTrackOn;
  final Color switchTrackOff;
  final Color checkboxColor;
  final Color checkColor;
  final Color progressColor;
  final Color cursorColor;

  static const light = AppThemeColors(
    background: AppPalette.white,
    cardColor: AppPalette.white,
    tileColor: AppPalette.grey150,
    appBarColor: AppPalette.red,
    bottomSheetColor: AppPalette.white,
    dialogColor: AppPalette.white,
    inputFillColor: AppPalette.white,
    textOnBackground: AppPalette.charcoal,
    textOnCard: AppPalette.charcoal,
    textOnButton: AppPalette.white,
    textOnAppBar: AppPalette.white,
    textSecondary: AppPalette.greyText,
    hintText: AppPalette.greyText,
    buttonColor: AppPalette.red,
    buttonDisabledColor: AppPalette.grey300,
    textOnButtonDisabled: AppPalette.greyMedium,
    iconColor: AppPalette.charcoal,
    iconOnButton: AppPalette.white,
    borderColor: AppPalette.grey500,
    dividerColor: AppPalette.grey400,
    success: AppPalette.green,
    warning: AppPalette.orange,
    info: AppPalette.greyText,
    error: AppPalette.errorRed,
    starColor: AppPalette.amber,
    shimmerBase: AppPalette.white,
    shimmerHighlight: AppPalette.grey250,
    dropdownColor: AppPalette.white,
    textOnDropdown: AppPalette.charcoal,
    dropdownSelectedColor: AppPalette.redPale,
    pickerBackground: AppPalette.white,
    pickerHeaderColor: AppPalette.red,
    textOnPickerHeader: AppPalette.white,
    textOnPicker: AppPalette.charcoal,
    pickerSelectedColor: AppPalette.red,
    textOnPickerSelected: AppPalette.white,
    pickerTodayColor: AppPalette.red,
    pickerDialColor: AppPalette.grey150,
    pickerDialHandColor: AppPalette.red,
    pickerHourMinuteColor: AppPalette.grey150,
    textOnPickerHourMinute: AppPalette.charcoal,
    chipColor: AppPalette.grey150,
    chipSelectedColor: AppPalette.red,
    textOnChip: AppPalette.charcoal,
    textOnChipSelected: AppPalette.white,
    switchThumbOn: AppPalette.white,
    switchThumbOff: AppPalette.grey500,
    switchTrackOn: AppPalette.red,
    switchTrackOff: AppPalette.grey300,
    checkboxColor: AppPalette.red,
    checkColor: AppPalette.white,
    progressColor: AppPalette.red,
    cursorColor: AppPalette.red,
  );

  static const dark = AppThemeColors(
    background: AppPalette.charcoalDark,
    cardColor: AppPalette.grey950,
    tileColor: AppPalette.grey925,
    appBarColor: AppPalette.red,
    bottomSheetColor: AppPalette.grey950,
    dialogColor: AppPalette.grey900,
    inputFillColor: AppPalette.grey950,
    textOnBackground: AppPalette.greyLight,
    textOnCard: AppPalette.greyLight,
    textOnButton: AppPalette.white,
    textOnAppBar: AppPalette.white,
    textSecondary: AppPalette.greyMedium,
    hintText: AppPalette.greyMedium,
    buttonColor: AppPalette.red,
    buttonDisabledColor: AppPalette.grey800,
    textOnButtonDisabled: AppPalette.greySteel,
    iconColor: AppPalette.greyLight,
    iconOnButton: AppPalette.white,
    borderColor: AppPalette.greySteel,
    dividerColor: AppPalette.grey750,
    success: AppPalette.greenBright,
    warning: AppPalette.orangeLight,
    info: AppPalette.greyMedium,
    error: AppPalette.errorRedBright,
    starColor: AppPalette.amber,
    shimmerBase: AppPalette.grey900,
    shimmerHighlight: AppPalette.grey700,
    dropdownColor: AppPalette.grey900,
    textOnDropdown: AppPalette.greyLight,
    dropdownSelectedColor: AppPalette.redDeep,
    pickerBackground: AppPalette.grey900,
    pickerHeaderColor: AppPalette.red,
    textOnPickerHeader: AppPalette.white,
    textOnPicker: AppPalette.greyLight,
    pickerSelectedColor: AppPalette.red,
    textOnPickerSelected: AppPalette.white,
    pickerTodayColor: AppPalette.salmon,
    pickerDialColor: AppPalette.grey925,
    pickerDialHandColor: AppPalette.red,
    pickerHourMinuteColor: AppPalette.grey925,
    textOnPickerHourMinute: AppPalette.greyLight,
    chipColor: AppPalette.grey925,
    chipSelectedColor: AppPalette.red,
    textOnChip: AppPalette.greyLight,
    textOnChipSelected: AppPalette.white,
    switchThumbOn: AppPalette.white,
    switchThumbOff: AppPalette.greySteel,
    switchTrackOn: AppPalette.red,
    switchTrackOff: AppPalette.grey800,
    checkboxColor: AppPalette.red,
    checkColor: AppPalette.white,
    progressColor: AppPalette.red,
    cursorColor: AppPalette.red,
  );

  // Required by ThemeExtension; not used for per-widget overrides.
  @override
  AppThemeColors copyWith() => this;

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppThemeColors(
      background: l(background, other.background),
      cardColor: l(cardColor, other.cardColor),
      tileColor: l(tileColor, other.tileColor),
      appBarColor: l(appBarColor, other.appBarColor),
      bottomSheetColor: l(bottomSheetColor, other.bottomSheetColor),
      dialogColor: l(dialogColor, other.dialogColor),
      inputFillColor: l(inputFillColor, other.inputFillColor),
      textOnBackground: l(textOnBackground, other.textOnBackground),
      textOnCard: l(textOnCard, other.textOnCard),
      textOnButton: l(textOnButton, other.textOnButton),
      textOnAppBar: l(textOnAppBar, other.textOnAppBar),
      textSecondary: l(textSecondary, other.textSecondary),
      hintText: l(hintText, other.hintText),
      buttonColor: l(buttonColor, other.buttonColor),
      buttonDisabledColor: l(buttonDisabledColor, other.buttonDisabledColor),
      textOnButtonDisabled: l(textOnButtonDisabled, other.textOnButtonDisabled),
      iconColor: l(iconColor, other.iconColor),
      iconOnButton: l(iconOnButton, other.iconOnButton),
      borderColor: l(borderColor, other.borderColor),
      dividerColor: l(dividerColor, other.dividerColor),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      info: l(info, other.info),
      error: l(error, other.error),
      starColor: l(starColor, other.starColor),
      shimmerBase: l(shimmerBase, other.shimmerBase),
      shimmerHighlight: l(shimmerHighlight, other.shimmerHighlight),
      dropdownColor: l(dropdownColor, other.dropdownColor),
      textOnDropdown: l(textOnDropdown, other.textOnDropdown),
      dropdownSelectedColor: l(
        dropdownSelectedColor,
        other.dropdownSelectedColor,
      ),
      pickerBackground: l(pickerBackground, other.pickerBackground),
      pickerHeaderColor: l(pickerHeaderColor, other.pickerHeaderColor),
      textOnPickerHeader: l(textOnPickerHeader, other.textOnPickerHeader),
      textOnPicker: l(textOnPicker, other.textOnPicker),
      pickerSelectedColor: l(pickerSelectedColor, other.pickerSelectedColor),
      textOnPickerSelected: l(textOnPickerSelected, other.textOnPickerSelected),
      pickerTodayColor: l(pickerTodayColor, other.pickerTodayColor),
      pickerDialColor: l(pickerDialColor, other.pickerDialColor),
      pickerDialHandColor: l(pickerDialHandColor, other.pickerDialHandColor),
      pickerHourMinuteColor: l(
        pickerHourMinuteColor,
        other.pickerHourMinuteColor,
      ),
      textOnPickerHourMinute: l(
        textOnPickerHourMinute,
        other.textOnPickerHourMinute,
      ),
      chipColor: l(chipColor, other.chipColor),
      chipSelectedColor: l(chipSelectedColor, other.chipSelectedColor),
      textOnChip: l(textOnChip, other.textOnChip),
      textOnChipSelected: l(textOnChipSelected, other.textOnChipSelected),
      switchThumbOn: l(switchThumbOn, other.switchThumbOn),
      switchThumbOff: l(switchThumbOff, other.switchThumbOff),
      switchTrackOn: l(switchTrackOn, other.switchTrackOn),
      switchTrackOff: l(switchTrackOff, other.switchTrackOff),
      checkboxColor: l(checkboxColor, other.checkboxColor),
      checkColor: l(checkColor, other.checkColor),
      progressColor: l(progressColor, other.progressColor),
      cursorColor: l(cursorColor, other.cursorColor),
    );
  }
}

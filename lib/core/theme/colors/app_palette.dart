import 'package:flutter/material.dart';

abstract final class AppPalette {
  // ── Basics ──
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const transparent = Color(0x00000000);

  // ── Reds (brand) ──
  static const red = Color(0xFF980C05);
  static const redDark = Color(0xFF6E0803);
  static const redDarkest = Color(0xFF3F0502);
  static const redDeep = Color(0xFF4A1512);
  static const redMuted = Color(0xFF8E1F18);
  static const redPale = Color(0xFFF4DCDA);
  static const salmon = Color(0xFFFFB4AB);
  static const pink = Color(0xFFFFDAD6);

  // ── Error reds ──
  static const errorRed = Color(0xFFD32F2F);
  static const errorRedBright = Color(0xFFF44336);
  static const errorRedSoft = Color(0xFFF26B6B);
  static const errorRedPale = Color(0xFFFBDAD7);
  static const errorRedDeep = Color(0xFF5A1F1F);
  static const errorRedDarkest = Color(0xFF5A0F0F);

  // ── Light greys ──
  static const grey50 = Color(0xFFF6F5F4);
  static const grey100 = Color(0xFFF5F5F5);
  static const grey150 = Color(0xFFEFEEED);
  static const grey200 = Color(0xFFE9E8E7);
  static const grey250 = Color(0xFFE6E5E4);
  static const grey300 = Color(0xFFE2E1E0);
  static const grey350 = Color(0xFFDAD9D8);
  static const grey400 = Color(0xFFDAD8D6);
  static const grey500 = Color(0xFFB5B3B1);

  // ── Mid / dark greys ──
  static const greyLight = Color(0xFFECECEC);
  static const greySilver = Color(0xFFC8C8C8);
  static const greyMedium = Color(0xFFB5B5B5);
  static const greySteel = Color(0xFF6F6F6F);
  static const greySlate = Color(0xFF616161);
  static const greyText = Color(0xFF5F5F5F);
  static const greyDark = Color(0xFF4A4A4A);
  static const grey700 = Color(0xFF4C4C4C);
  static const grey750 = Color(0xFF454545);
  static const grey800 = Color(0xFF444444);
  static const grey850 = Color(0xFF3F3F3F);
  static const grey900 = Color(0xFF3A3A3A);
  static const grey925 = Color(0xFF333333);
  static const grey950 = Color(0xFF2C2C2C);
  static const charcoal = Color(0xFF2B2B2B);
  static const charcoalDark = Color(0xFF232323);
  static const nearBlack = Color(0xFF1F1F1F);
  static const nearBlack2 = Color(0xFF1C1C1C);
  static const nearBlack3 = Color(0xFF1A1A1A);

  // ── Greens ──
  static const green = Color(0xFF1F9D55);
  static const greenBright = Color(0xFF34C77B);
  static const greenMedium = Color(0xFF43A047);
  static const greenPale = Color(0xFFE8F5E9);

  // ── Oranges / yellows ──
  static const orange = Color(0xFFE07B1C);
  static const orangeLight = Color(0xFFF5A04A);
  static const orangeDark = Color(0xFFF57F17);
  static const amber = Color(0xFFFFC107);
  static const yellowPale = Color(0xFFFFFDE7);

  // ── Blues ──
  static const blue = Color(0xFF1E88E5);
  static const bluePale = Color(0xFFE3F2FD);
}

import 'package:flutter/material.dart';

class ThemeColors {
  static final colorScheme = Color(0xff023436);
  static final shadow1 = Color(0xffBBCBCB);
  static final shadow2 = Color(0xffEFF7CF);

  static final primaryWhite = Color(0xffFAFAFF);
  static final secondaryWhite = Color(0xffFFFCF9);
  static final grey = Color(0xffA7AAA4);

  static final primaryGreen = Color(0xff5FBB97);
  static final secondaryGreen = Color(0xffF3FFE1);

  static final primaryBlack = Color(0xff0E131F);
  static final secondaryBlack = Color(0xff0B0A07);
}

class Themes {
  static final lightTheme = ThemeData(
    // Individual Color elements
    primaryColorDark: ThemeColors.primaryBlack,
    colorSchemeSeed: ThemeColors.colorScheme,
    scaffoldBackgroundColor: ThemeColors.primaryWhite,
    shadowColor: ThemeColors.shadow1,

    // Widget Themes
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: ThemeColors.secondaryWhite,
      iconTheme: WidgetStateMapper({
        WidgetState.selected: IconThemeData(color: ThemeColors.primaryGreen),
      }),
      labelTextStyle: WidgetStateMapper({
        WidgetState.selected: TextStyle(color: ThemeColors.primaryGreen),
      }),
    ),

    fontFamily: 'Roboto',

    textTheme: TextTheme(
      headlineSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      headlineMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      headlineLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),

      bodyLarge: TextStyle(fontSize: 16),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateColor.fromMap({
          WidgetState.any: ThemeColors.primaryWhite,
        }),
        foregroundColor: WidgetStateColor.fromMap({
          WidgetState.any: ThemeColors.primaryBlack,
        }),
      ),
    ),

    searchBarTheme: SearchBarThemeData(
      hintStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      ),
      backgroundColor: WidgetStatePropertyAll(ThemeColors.secondaryWhite),
    ),
    searchViewTheme: SearchViewThemeData(
      backgroundColor: ThemeColors.primaryWhite,
      constraints: BoxConstraints(maxHeight: 200),
    ),
  );
}

import 'package:curesage/utils/theme/text_theme.dart';
import 'package:curesage/utils/theme/textfield_theme.dart';
import 'package:flutter/material.dart';
import 'appbar_theme.dart';
import 'bottom_sheet_theme.dart';
import 'checkbox_theme.dart';
import 'chip_theme.dart';
import 'elevated_button_theme.dart';


class CAppTheme{
  CAppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Lustria',
    brightness: Brightness.light,
    primaryColor: Color(0xFF3677FE),
    scaffoldBackgroundColor: Colors.white,
    textTheme: CTextTheme.lightTextTheme,
    elevatedButtonTheme: CElevatedButtonTheme.lightElevatedButtonTheme,
    appBarTheme: CAppBarTheme.lightAppBarTheme,
    bottomSheetTheme: CBottomSheetTheme.lightBottomSheetTheme,
    checkboxTheme: CCheckboxTheme.lightCheckboxTheme,
    chipTheme: CChipTheme.lightChipTheme,
    inputDecorationTheme: CTextFieldTheme.lightInputDecorationTheme,
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Lustria',
    brightness: Brightness.dark,
    primaryColor: Color(0xFF3677FE),
    scaffoldBackgroundColor: Colors.black,
    textTheme: CTextTheme.darkTextTheme,
    elevatedButtonTheme: CElevatedButtonTheme.darkElevatedButtonTheme,
    appBarTheme: CAppBarTheme.darkAppBarTheme,
    bottomSheetTheme: CBottomSheetTheme.lightBottomSheetTheme,
    checkboxTheme: CCheckboxTheme.darkCheckboxTheme,
    chipTheme: CChipTheme.darkChipTheme,
    inputDecorationTheme: CTextFieldTheme.darkInputDecorationTheme,
  );

}
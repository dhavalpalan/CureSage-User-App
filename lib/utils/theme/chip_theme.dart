import 'package:flutter/material.dart';

class CChipTheme {
  CChipTheme._();

  static ChipThemeData lightChipTheme = ChipThemeData(
    disabledColor: Colors.grey.withValues(),
    labelStyle: const TextStyle(color: Colors.black),
    selectedColor: Color(0xFF3677FE),
    padding: const EdgeInsets.symmetric(horizontal: 17.0, vertical: 17),
    checkmarkColor: Colors. white,
  );
  static ChipThemeData darkChipTheme = const ChipThemeData(
    disabledColor: Colors.grey,
    labelStyle: TextStyle(color: Colors.white),
    selectedColor: Color(0xFF3766FE),
    padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 12),
    checkmarkColor: Colors.white,
  );
}


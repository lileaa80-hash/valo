import 'package:flutter/material.dart';

const kBg = Color(0xFF0F1923);
const kCard = Color(0xFF1B2733);
const kRed = Color(0xFFFF4655);

ThemeData appTheme() {
  final base = ThemeData.dark();
  return base.copyWith(
    scaffoldBackgroundColor: kBg,
    colorScheme: const ColorScheme.dark(primary: kRed, surface: kCard),
    appBarTheme: const AppBarTheme(
      backgroundColor: kBg,
      elevation: 0,
      centerTitle: false,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: kBg,
      selectedItemColor: kRed,
      unselectedItemColor: Colors.white54,
      type: BottomNavigationBarType.fixed,
    ),
  );
}

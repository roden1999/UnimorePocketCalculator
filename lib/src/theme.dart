import 'package:flutter/material.dart';

const navy = Color(0xFF122638);
const deepNavy = Color(0xFF091925);
const electricBlue = Color(0xFF0EA5E9);
const teal = Color(0xFF14B8A6);
const amber = Color(0xFFF59E0B);
const violet = Color(0xFF7C3AED);
const surfaceBlue = Color(0xFFF4F7FB);
const mutedInk = Color(0xFF64748B);

ThemeData buildTheme({Brightness brightness = Brightness.light}) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: electricBlue,
    brightness: brightness,
    primary: electricBlue,
    secondary: const Color(0xFFFF6B45),
    surface: dark ? const Color(0xFF13283A) : Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'OpenSans',
    scaffoldBackgroundColor: dark ? deepNavy : surfaceBlue,
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: Colors.white,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xFF13283A) : Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        side: BorderSide(
          color: dark ? const Color(0xFF294155) : const Color(0xFFE5EDF4),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF13283A) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: dark ? const Color(0xFF365066) : const Color(0xFFD5E1EC),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: electricBlue, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: navy,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
  );
}

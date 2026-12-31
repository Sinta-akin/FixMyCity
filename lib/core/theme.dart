// FixMyStreet — Core Theme (Apple-inspired minimalist)
// ponytail: no external UI kit, pure Material 3 with Apple HIG values
// Design tokens match Stitch frontend specification exactly

import 'package:flutter/material.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';

/// Light mode — off-white canvas (#F6F8F7), white cards (#FFFFFF),
/// hairline borders (#6F7A70), deep green primary (#137547).
final ThemeData fixMyStreetLightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF137547), // Deep green — primary brand
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE5F1FF),
    onPrimaryContainer: Color(0xFF004A99),
    secondary: Color(0xFF456081), // Header navy
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF2F2F7),
    onSecondaryContainer: Color(0xFF3A3A3C),
    tertiary: Color(0xFFFF6B35), // CTA orange
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFFF3B30), // Crimson
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFF6F8F7), // Off-white canvas
    onSurface: Color(0xFF181D19),
    surfaceContainerHighest: Color(0xFFDAE5DA),
    onSurfaceVariant: Color(0xFF3F4941),
    outline: Color(0xFF6F7A70), // Hairline border
    outlineVariant: Color(0xFFBEC9BF),
    inverseSurface: Color(0xFF181D19),
    onInverseSurface: Color(0xFFF5F5F7),
    inversePrimary: Color(0xFF3A9AFF),
    surfaceTint: Colors.transparent,
  ),
  scaffoldBackgroundColor: const Color(0xFFF6F8F7),
  cardColor: Colors.white,
  dividerColor: const Color(0xFF6F7A70),
  fontFamily: 'Inter',
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.1,
    ),
    labelLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF137547),
      foregroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF137547),
      side: const BorderSide(color: Color(0xFF137547), width: 1),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: const Color(0xFF137547),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF2F2F7),
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0x0D000000), width: 0.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0x0D000000), width: 0.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF137547), width: 1),
    ),
    hintStyle: const TextStyle(color: Color(0xFF8E8E93), fontSize: 15),
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0x0D000000), width: 0.5),
    ),
    margin: EdgeInsets.zero,
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Color(0xFFF6F8F7),
    elevation: 0,
    type: BottomNavigationBarType.fixed,
    selectedItemColor: Color(0xFF137547),
    unselectedItemColor: Color(0xFF8E8E93),
    selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    unselectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
  ),
  chipTheme: const ChipThemeData(
    backgroundColor: Color(0xFFF2F2F7),
    selectedColor: Color(0xFFE5F1FF),
    secondarySelectedColor: Color(0xFFFFE5CC),
    disabledColor: Color(0xFFF2F2F7),
    labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    secondaryLabelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    shape: StadiumBorder(
      side: BorderSide(color: Color(0x0D000000), width: 0.5),
    ),
  ),
  extensions: const <ThemeExtension<dynamic>>[FixMyCityThemeExtension()],
);

/// Dark mode — charcoal canvas (#0D0D0F), elevated slate (#1C1C1E),
/// hairline borders (#3A3A3C).
final ThemeData fixMyStreetDarkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: const ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF137547),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF004A99),
    onPrimaryContainer: Color(0xFFC6E0FF),
    secondary: Color(0xFF456081),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFF1C1C1E),
    onSecondaryContainer: Color(0xFFE5E5EA),
    tertiary: Color(0xFFFF6B35),
    onTertiary: Color(0xFF000000),
    error: Color(0xFFFF3B30),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFF1C1C1E),
    onSurface: Color(0xFFF5F5F7),
    surfaceContainerHighest: Color(0xFF2C2C2E),
    onSurfaceVariant: Color(0xFF8E8E93),
    outline: Color(0xFF3A3A3C),
    outlineVariant: Color(0xFF4A4A4C),
    inverseSurface: Color(0xFFF5F5F7),
    onInverseSurface: Color(0xFF0D0D0F),
    inversePrimary: Color(0xFF3A9AFF),
    surfaceTint: Colors.transparent,
  ),
  scaffoldBackgroundColor: const Color(0xFF000000),
  cardColor: const Color(0xFF1C1C1E),
  dividerColor: const Color(0xFF3A3A3C),
  fontFamily: 'Inter',
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.25,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    bodyLarge: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    bodyMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    labelLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF137547),
      foregroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF137547),
      side: const BorderSide(color: Color(0xFF137547), width: 1),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: const Color(0xFF137547),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF2C2C2E),
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF4A4A4C), width: 0.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF4A4A4C), width: 0.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF137547), width: 1),
    ),
    hintStyle: TextStyle(color: const Color(0xFF8E8E93), fontSize: 15),
  ),
  cardTheme: CardThemeData(
    color: const Color(0xFF1C1C1E),
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFF3A3A3C), width: 0.5),
    ),
    margin: EdgeInsets.zero,
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Color(0xFF1C1C1E),
    elevation: 0,
    type: BottomNavigationBarType.fixed,
    selectedItemColor: Color(0xFF137547),
    unselectedItemColor: Color(0xFF8E8E93),
    selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    unselectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
  ),
  chipTheme: const ChipThemeData(
    backgroundColor: Color(0xFF2C2C2E),
    selectedColor: Color(0xFF137547),
    secondarySelectedColor: Color(0xFF3A9AFF),
    disabledColor: Color(0xFF2C2C2E),
    labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    secondaryLabelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    shape: StadiumBorder(
      side: BorderSide(color: Color(0xFF4A4A4C), width: 0.5),
    ),
  ),
  extensions: const <ThemeExtension<dynamic>>[FixMyCityThemeExtension()],
);

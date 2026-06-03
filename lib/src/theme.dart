import 'package:flutter/material.dart';

ThemeData buildBoringTuskTheme() {
  const seed = Color(0xFF8A4F2A);
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.light,
    surface: Color(0xFFFFF8EA),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme.copyWith(
      primary: seed,
      secondary: const Color(0xFFC88322),
      tertiary: const Color(0xFF6E7D3A),
      surface: const Color(0xFFFFF8EA),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFF4DC),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      backgroundColor: Color(0xFFFFF4DC),
      foregroundColor: Color(0xFF3B2618),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

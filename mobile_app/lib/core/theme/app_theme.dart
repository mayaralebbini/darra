import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color charcoal = Color(0xFF161D24);
  static const Color darkGray = Color(0xFF404850);
  static const Color lightGray = Color(0xFFF4F5F6);

  static ThemeData get light {
    final ColorScheme colorScheme =
        ColorScheme.fromSeed(
          seedColor: charcoal,
          brightness: Brightness.light,
        ).copyWith(
          primary: charcoal,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: charcoal,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: charcoal,
        centerTitle: true,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: charcoal, width: 1.5),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class AppTheme {
  // Colors
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF12121A);
  static const Color surfaceElevated = Color(0xFF1C1C28);
  static const Color primaryGold = Color(0xFFC9A84C);
  static const Color primaryGoldLight = Color(0xFFE8C96A);
  static const Color lightSquare = Color(0xFFEEDD88);
  static const Color darkSquare = Color(0xFFB58863);
  static const Color selectedSquare = Color(0xFF7FC97F);
  static const Color legalMoveEmpty = Color(0xFF4CAF7D);
  static const Color legalMoveCapture = Color(0xFFE94560);
  static const Color checkSquare = Color(0xFFE94560);
  static const Color lastMoveHighlight = Color(0xFFE8C56D);
  static const Color boardBorder = Color(0xFF6B4226);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF8888AA);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: primaryGold,
          secondary: primaryGoldLight,
          surface: surface,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
              color: textPrimary, fontWeight: FontWeight.bold, letterSpacing: 3),
          displayMedium: TextStyle(
              color: textPrimary, fontWeight: FontWeight.bold, letterSpacing: 2),
          titleLarge: TextStyle(
              color: textPrimary, fontWeight: FontWeight.w600, fontSize: 20),
          titleMedium: TextStyle(color: textSecondary, fontSize: 14),
          bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
          bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGold,
            foregroundColor: Colors.black,
            textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 1.5),
            padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 8,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryGold,
            side: const BorderSide(color: primaryGold, width: 1.5),
            textStyle: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 16, letterSpacing: 1),
            padding:
                const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );
}

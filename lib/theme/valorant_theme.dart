import 'package:flutter/material.dart';

/// Paleta de colores y tema oscuro oficial de Valorant Explorer.
class ValorantTheme {
  ValorantTheme._();

  static const Color primaryRed = Color(0xFFFF4655);
  static const Color primaryRedShade = Color(0xFFE03E4B);
  static const Color backgroundDark = Color(0xFF0F1923);
  static const Color surfaceCard = Color(0xFF17222D);
  static const Color surfaceDetailCard = Color(0xFF1A2733);
  static const Color surfaceChip = Color(0xFF233241);
  static const Color imageBoxDark = Color(0xFF0C141D);
  static const Color textPrimary = Color(0xFFECE8E1);
  static const Color textBody = Color(0xFFC5CFD9);
  static const Color textSecondary = Color(0xFF8B97A4);
  static const Color starGold = Color(0xFFFFD700);
  static const Color starInactive = Color(0xFFCBD5E1);

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryRed,
      brightness: Brightness.dark,
      primary: primaryRed,
      onPrimary: Colors.white,
      surface: surfaceCard,
      onSurface: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 4,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1F2D3A),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryRed,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryRed,
          side: const BorderSide(color: primaryRed),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

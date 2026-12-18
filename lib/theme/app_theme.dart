import 'package:flutter/material.dart';

/// Toutes les couleurs de l’app au même endroit.
class AppColors {
  AppColors._();

  static const background = Color(0xFFF6F8FC);
  static const ink = Color(0xFF182235);
  static const body = Color(0xFF566378);
  // Gris secondaire : contraste ≥ 4,5:1 sur fond blanc.
  static const muted = Color(0xFF66748A);
  static const line = Color(0xFFDCE4ED);
  static const teal = Color(0xFF27877F);
  static const tealDark = Color(0xFF216C66);
  static const gold = Color(0xFFFFC857);
  static const goldDeep = Color(0xFFB7791F);
  static const goldInk = Color(0xFF8A5A00);
  static const goldSoft = Color(0xFFFFF3D8);
  static const success = Color(0xFF21875E);
  static const danger = Color(0xFFD94848);
  static const link = Color(0xFF2F6F9F);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFDB9A25),
        secondary: AppColors.teal,
        surface: Colors.white,
        onSurface: AppColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      fontFamily: 'Roboto',
    );
  }
}

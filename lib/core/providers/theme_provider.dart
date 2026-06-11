import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_provider.g.dart';

/// App color constants
class AppColors {
  // Original colors
  static const Color gold = Color(0xFFC9A633);
  static const Color goldDark = Color(0xFFB8962E);
  static const Color background = Color(0xFFF9F8F3);
  static const Color fieldBackground = Color(0xFFF6F6F6);
  static const Color fieldBorder = Color(0xFFE7D7B2);
  static const Color buttonSecondary = Color(0xFF8FAFB2);
  static const Color orange = Color(0xFFE38A2F);
  static const Color tagOrange = Color(0xFFF0A46A);
  static const Color refundGreen = Color(0xFF57B88A);
  static const Color available = Color(0xFF52B788);
  static const Color teal1 = Color(0xFF185E6C);
  static const Color teal2 = Color(0xFF0B3E4A);
  static const Color charcoal = Color(0xFF2C3E3F);
  static const Color textGray = Color(0xFF7A8A8D);
  static const Color surfaceWhite = Colors.white;

  // Premium colors from Uppuveli Beach website
  static const Color cream = Color(0xFFFFFBF0);
  static const Color softGold = Color(0xFFD4AF37);
  static const Color oceanBlue = Color(0xFF4A90A4);
  static const Color sand = Color(0xFFF5E6D3);
  static const Color deepTeal = Color(0xFF0D3B2E);
  static const Color lightBlue = Color(0xFF87CEEB);

  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
}

/// Theme provider - provides app theme configuration
@riverpod
ThemeData appTheme(Ref ref) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      brightness: Brightness.light,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.gold,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.fieldBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
    ),
  );
}

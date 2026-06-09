import 'package:flutter/material.dart';

class AppColors {
  static const primary     = Color(0xFF1565C0);
  static const primaryLight= Color(0xFF1E88E5);
  static const primaryDark = Color(0xFF0D47A1);
  static const background  = Color(0xFFF0F4FF);
  static const white       = Color(0xFFFFFFFF);
  static const textDark    = Color(0xFF1A1A2E);
  static const textGrey    = Color(0xFF6B7280);
  static const success     = Color(0xFF4CAF50);
  static const red         = Color(0xFFDC2626);

  static const Map<String, Color> categoryColors = {
    'Animais' : Color(0xFFFF8C42),
    'Frutas'  : Color(0xFFE05C5C),
    'Cores'   : Color(0xFF9B59B6),
    'Números' : Color(0xFF27AE60),
    'Saudações': Color(0xFF2980B9),
    'Lugares' : Color(0xFFE67E22),
    'Natureza': Color(0xFF1ABC9C),
    'Pessoas' : Color(0xFFE91E63),
    'Sentimentos': Color(0xFFFF5722),
  };
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: AppColors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    ),
  );
}

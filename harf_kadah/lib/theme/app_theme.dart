import 'package:flutter/material.dart';

class AppColors {
  static const darkGreen = Color(0xFF102D1F);
  static const lime = Color(0xFFD9ED72);
  static const mint = Color(0xFFF1FAF6);
  static const orange = Color(0xFFF8B63E);
  static const sage = Color(0xFF8F9C92);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.darkGreen,
        primary: AppColors.darkGreen,
        secondary: AppColors.lime,
      ),
      scaffoldBackgroundColor: AppColors.mint,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: AppColors.lime,
        centerTitle: false,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkGreen,
        selectedItemColor: AppColors.lime,
        unselectedItemColor: AppColors.sage,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lime,
          foregroundColor: AppColors.darkGreen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

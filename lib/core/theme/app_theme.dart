
import 'package:flutter/material.dart';

// الألوان الرئيسية للتطبيق
class AppColors {
  static const Color background = Color(0xFF101D32);
  static const Color card = Color(0xFF202E48);
  static const Color teal = Color(0xFF087F78);
  static const Color green = Color(0xFF18D69A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color muted = Color(0xFF9EACC2);
  static const Color red = Color(0xFFFF647C);
}

// إعدادات التصميم العامة
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.green,
        secondary: AppColors.teal,
        surface: AppColors.card,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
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
          borderSide: const BorderSide(
            color: AppColors.green,
            width: 1.3,
          ),
        ),
      ),
    );
  }
}

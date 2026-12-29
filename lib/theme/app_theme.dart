import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand Colours ──
  static const Color background = Color(0xFFCFE0C5);
  static const Color circleBg = Color(0xFFE8F0E2);
  static const Color circleDark = Color(0xFF6A8F6A);
  static const Color circleLight = Color(0xFFF4F8F0);
  static const Color title = Color(0xFF3A5C3A);
  static const Color subtitle = Color(0xFF6A8F6A);
  static const Color buttonBg = Color(0xFF7A9E7A);
  static const Color buttonText = Color(0xFFFFFFFF);
  static const Color versionText = Color(0xFF8AAA8A);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        fontFamily: 'RobotoSlab',
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.light(
          primary: AppColors.buttonBg,
          onPrimary: AppColors.buttonText,
        ),
        textSelectionTheme: TextSelectionThemeData(
          selectionColor: Colors.blue.withValues(alpha: 0.4),
          selectionHandleColor: Colors.blue,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.buttonBg,
            foregroundColor: AppColors.buttonText,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: AppColors.title,
            letterSpacing: 4,
            fontFamily: 'RobotoSlab',
          ),
          titleSmall: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColors.subtitle,
            letterSpacing: 3,
            fontFamily: 'RobotoSlab',
          ),
          bodySmall: TextStyle(
            fontSize: 11,
            color: AppColors.versionText,
            letterSpacing: 1.2,
            fontFamily: 'RobotoSlab',
          ),
          labelLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
            fontFamily: 'RobotoSlab',
          ),
        ),
      );
}

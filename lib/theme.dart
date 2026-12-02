import 'package:flutter/material.dart';

/// Central place for Mom's Kitchen colors.
class AppColors {
  static const Color cream = Color(0xFFFFF8E7);   // background
  static const Color brickRed = Color(0xFFB33A3A); // primary
  static const Color sage = Color(0xFF7A9E7E);     // accent
  static const Color brown = Color(0xFF3E2C23);    // text
}

/// Builds the Material 3 theme used by the whole app.
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brickRed,
      primary: AppColors.brickRed,
      secondary: AppColors.sage,
      background: AppColors.cream,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.brickRed,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),

    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: AppColors.brown),
      bodyLarge: TextStyle(color: AppColors.brown),
    ),
  );
}
import 'package:flutter/material.dart';

/// Night palette: the app is used in a dark room, so dark mode is the reference.
abstract final class AppColors {
  static const night = Color(0xFF1E1B4B);
  static const nightSurface = Color(0xFF2A2766);
  static const moon = Color(0xFFFDE68A);
  static const lavender = Color(0xFFC7D2FE);
  static const lavenderMuted = Color(0xFFA5B4FC);

  static const day = Color(0xFFF5F3FF);
  static const daySurface = Color(0xFFFFFFFF);
  static const indigo = Color(0xFF4338CA);
  static const indigoMuted = Color(0xFF6366F1);
  static const ink = Color(0xFF1E1B4B);
  static const inkMuted = Color(0xFF4B5563);
}

abstract final class AppTheme {
  static ThemeData get light => _build(
    const ColorScheme.light(
      primary: AppColors.indigo,
      onPrimary: Colors.white,
      secondary: AppColors.indigoMuted,
      surface: AppColors.day,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      surfaceContainer: AppColors.daySurface,
      outline: AppColors.indigoMuted,
    ),
  );

  static ThemeData get dark => _build(
    const ColorScheme.dark(
      primary: AppColors.moon,
      onPrimary: AppColors.night,
      secondary: AppColors.lavenderMuted,
      surface: AppColors.night,
      onSurface: AppColors.lavender,
      onSurfaceVariant: AppColors.lavenderMuted,
      surfaceContainer: AppColors.nightSurface,
      outline: AppColors.lavenderMuted,
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    const buttonShape = StadiumBorder();
    const buttonSize = Size.fromHeight(56);
    const buttonText = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
        ),
      ),
    );
  }
}

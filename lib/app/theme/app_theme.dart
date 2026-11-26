import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Builds Material 3 dark and light themes for Pulse.
class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    const palette = PulseThemeColors.dark;
    final textTheme = AppTypography.buildTextTheme(
      primary: palette.textPrimary,
      secondary: palette.textSecondary,
      muted: palette.textMuted,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme.dark(
        primary: palette.accent,
        secondary: palette.secondaryAccent,
        surface: palette.surface,
        error: palette.favorite,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onSurface: palette.textPrimary,
      ),
      textTheme: textTheme,
      dividerColor: palette.border,
      cardColor: palette.card,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: palette.textPrimary,
        titleTextStyle: textTheme.titleLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.cardElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      extensions: const [palette],
    );
  }

  static ThemeData light() {
    const palette = PulseThemeColors.light;
    final textTheme = AppTypography.buildTextTheme(
      primary: palette.textPrimary,
      secondary: palette.textSecondary,
      muted: palette.textMuted,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme.light(
        primary: palette.accent,
        secondary: palette.secondaryAccent,
        surface: palette.surface,
        error: palette.favorite,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: palette.textPrimary,
      ),
      textTheme: textTheme,
      dividerColor: palette.border,
      cardColor: palette.card,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: palette.textPrimary,
        titleTextStyle: textTheme.titleLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
      extensions: const [palette],
    );
  }
}

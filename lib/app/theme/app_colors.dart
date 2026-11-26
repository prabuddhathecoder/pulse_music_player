import 'package:flutter/material.dart';

/// Core color palette for Pulse Music Player (Dark mandatory + Light bonus).
class AppColors {
  AppColors._();

  // Brand accents
  static const Color violetPrimary = Color(0xFF8B5CF6);
  static const Color cyanPulse = Color(0xFF22D3EE);
  static const Color coralHeart = Color(0xFFFB7185);
  static const Color emeraldSuccess = Color(0xFF34D399);
  static const Color amberWarm = Color(0xFFF59E0B);

  // Dark palette (Nocturnal Studio)
  static const Color darkBackground = Color(0xFF090B10);
  static const Color darkSurface = Color(0xFF111520);
  static const Color darkCard = Color(0xFF171C2B);
  static const Color darkCardElevated = Color(0xFF1F263A);
  static const Color darkBorder = Color(0x14FFFFFF);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Light palette (Alabaster Studio)
  static const Color lightBackground = Color(0xFFF6F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFEEF1F8);
  static const Color lightCardElevated = Color(0xFFE4E8F4);
  static const Color lightBorder = Color(0x140F172A);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF64748B);

  // Time-of-day mood accents
  static Color moodAccentForHour(int hour) {
    if (hour >= 5 && hour < 12) {
      return const Color(0xFFF59E0B); // Morning warm gold
    } else if (hour >= 12 && hour < 17) {
      return cyanPulse; // Afternoon electric cyan
    } else {
      return violetPrimary; // Evening deep violet
    }
  }
}

/// ThemeExtension providing semantic Pulse colors to all widgets.
@immutable
class PulseThemeColors extends ThemeExtension<PulseThemeColors> {
  const PulseThemeColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.cardElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.secondaryAccent,
    required this.favorite,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color cardElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color secondaryAccent;
  final Color favorite;

  static const dark = PulseThemeColors(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    card: AppColors.darkCard,
    cardElevated: AppColors.darkCardElevated,
    border: AppColors.darkBorder,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    accent: AppColors.violetPrimary,
    secondaryAccent: AppColors.cyanPulse,
    favorite: AppColors.coralHeart,
  );

  static const light = PulseThemeColors(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    card: AppColors.lightCard,
    cardElevated: AppColors.lightCardElevated,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    accent: Color(0xFF7C3AED),
    secondaryAccent: Color(0xFF0891B2),
    favorite: Color(0xFFE11D48),
  );

  @override
  PulseThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? cardElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? secondaryAccent,
    Color? favorite,
  }) {
    return PulseThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      cardElevated: cardElevated ?? this.cardElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
      favorite: favorite ?? this.favorite,
    );
  }

  @override
  PulseThemeColors lerp(ThemeExtension<PulseThemeColors>? other, double t) {
    if (other is! PulseThemeColors) return this;
    return PulseThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      secondaryAccent: Color.lerp(secondaryAccent, other.secondaryAccent, t)!,
      favorite: Color.lerp(favorite, other.favorite, t)!,
    );
  }
}

extension PulseThemeContextX on BuildContext {
  PulseThemeColors get pulseColors =>
      Theme.of(this).extension<PulseThemeColors>() ?? PulseThemeColors.dark;
}

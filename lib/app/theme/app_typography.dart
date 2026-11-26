import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Responsive 4-tier typography scale for Pulse.
class AppTypography {
  AppTypography._();

  static TextTheme buildTextTheme({
    required Color primary,
    required Color secondary,
    required Color muted,
  }) {
    return TextTheme(
      // Tier 1: Display / Screen greetings & Now Playing title
      headlineMedium: TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.2,
        color: primary,
      ),
      // Tier 2: Section headers
      titleLarge: TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.25,
        color: primary,
      ),
      // Tier 3: Track titles / Cards
      titleMedium: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: primary,
      ),
      // Tier 4: Body / Artists / Captions
      bodyMedium: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: secondary,
      ),
      bodySmall: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: muted,
      ),
      labelMedium: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: primary,
      ),
    );
  }
}

import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Consistent 4/8dp grid spacing and border radius system.
class AppSpacing {
  AppSpacing._();

  static double get xxs => 4.w;
  static double get xs => 8.w;
  static double get sm => 12.w;
  static double get md => 16.w;
  static double get lg => 24.w;
  static double get xl => 32.w;

  static double get vXxs => 4.h;
  static double get vXs => 8.h;
  static double get vSm => 12.h;
  static double get vMd => 16.h;
  static double get vLg => 24.h;
  static double get vXl => 32.h;

  static double get radiusSm => 8.r;
  static double get radiusMd => 12.r;
  static double get radiusLg => 18.r;
  static double get radiusXl => 24.r;
}

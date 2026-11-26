import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/shimmer_placeholder.dart';

/// Shimmer loading skeleton mirroring the Home carousel + track list layout.
class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final cardWidth = 156.w.clamp(132.0, 200.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: ShimmerPlaceholder(width: 180.w, height: 22.h),
        ),
        SizedBox(height: AppSpacing.vSm),
        SizedBox(
          height: cardWidth + 54,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            itemCount: 4,
            separatorBuilder: (_, _) => SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, _) => ShimmerPlaceholder(
              width: cardWidth,
              height: cardWidth + 46,
              borderRadius: AppSpacing.radiusLg,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.vLg),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: ShimmerPlaceholder(width: 160.w, height: 22.h),
        ),
        SizedBox(height: AppSpacing.vSm),
        ...List.generate(
          6,
          (_) => Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 5.h,
            ),
            child: ShimmerPlaceholder(
              width: double.infinity,
              height: 68,
              borderRadius: AppSpacing.radiusMd,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Reusable API / network error state widget with an accessible Retry action.
class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'Something went wrong',
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.vLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68.w.clamp(56.0, 84.0),
              height: 68.w.clamp(56.0, 84.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.favorite.withValues(alpha: 0.14),
                border: Border.all(
                  color: colors.favorite.withValues(alpha: 0.35),
                ),
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 30.w.clamp(24.0, 38.0),
                color: colors.favorite,
              ),
            ),
            SizedBox(height: AppSpacing.vMd),
            Text(
              title,
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.vXs),
            Text(
              message,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.vMd),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(140, 48),
                backgroundColor: colors.accent,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

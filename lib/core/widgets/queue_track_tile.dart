import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../shared/models/track.dart';
import 'artwork_image.dart';
import 'equalizer_indicator.dart';

/// Queue list row with active highlight, equalizer indicator, and drag handle.
class QueueTrackTile extends StatelessWidget {
  const QueueTrackTile({
    super.key,
    required this.track,
    required this.queueIndex,
    required this.isCurrent,
    required this.isPlaying,
    required this.onTap,
    this.showDragHandle = true,
  });

  final Track track;
  final int queueIndex;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onTap;
  final bool showDragHandle;

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;
    final disabled = !track.hasPreview;

    return Opacity(
      opacity: disabled ? 0.52 : 1.0,
      child: Material(
        color: isCurrent
            ? colors.accent.withValues(alpha: 0.18)
            : colors.card.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: isCurrent
                    ? colors.accent.withValues(alpha: 0.6)
                    : colors.border,
              ),
            ),
            child: Row(
              children: [
                ArtworkImage(
                  imageUrl: track.artworkForSize(160),
                  size: 46.w.clamp(42.0, 54.0),
                  borderRadius: AppSpacing.radiusSm,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title,
                        style: textTheme.titleMedium?.copyWith(
                          color: isCurrent
                              ? colors.secondaryAccent
                              : colors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        disabled ? 'Preview unavailable' : track.artist,
                        style: textTheme.bodySmall?.copyWith(
                          color: disabled
                              ? colors.favorite
                              : colors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (isCurrent) ...[
                  SizedBox(width: 8.w),
                  EqualizerIndicator(
                    isPlaying: isPlaying,
                    size: 16,
                    color: colors.secondaryAccent,
                  ),
                ],
                if (showDragHandle)
                  ReorderableDragStartListener(
                    index: queueIndex,
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: Icon(Icons.drag_handle_rounded, size: 22),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

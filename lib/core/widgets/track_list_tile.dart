import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../features/player/presentation/providers/player_provider.dart';
import '../../shared/models/track.dart';
import '../../shared/providers/favorites_provider.dart';
import 'artwork_image.dart';
import 'equalizer_indicator.dart';
import 'favorite_button.dart';

/// Reusable track list row used across Home, Search, and Favorites.
class TrackListTile extends ConsumerWidget {
  const TrackListTile({
    super.key,
    required this.track,
    required this.onTap,
    this.index,
    this.showFavoriteButton = true,
    this.trailing,
  });

  final Track track;
  final VoidCallback onTap;
  final int? index;
  final bool showFavoriteButton;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;
    final isActive = ref.watch(isTrackActiveProvider(track.id));
    final isPlaying = ref.watch(isTrackCurrentlyPlayingProvider(track.id));
    final isFavorite = ref.watch(isTrackFavoriteProvider(track.id));

    final disabled = !track.hasPreview;
    final artworkSize = 54.w.clamp(48.0, 64.0);

    return Semantics(
      button: true,
      enabled: !disabled,
      label:
          '${track.title} by ${track.artist}'
          '${isActive ? ', currently loaded' : ''}'
          '${disabled ? ', preview unavailable' : ''}',
      child: Opacity(
        opacity: disabled ? 0.56 : 1.0,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 4.h,
          ),
          child: Material(
            color: isActive
                ? colors.accent.withValues(alpha: 0.14)
                : colors.card.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: InkWell(
              onTap: disabled ? null : onTap,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: Container(
                constraints: const BoxConstraints(minHeight: 68),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: isActive
                        ? colors.accent.withValues(alpha: 0.55)
                        : colors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        ArtworkImage(
                          imageUrl: track.artworkForSize(200),
                          size: artworkSize,
                          borderRadius: AppSpacing.radiusSm,
                        ),
                        if (isActive)
                          Container(
                            width: artworkSize,
                            height: artworkSize,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                            ),
                            child: Center(
                              child: EqualizerIndicator(
                                isPlaying: isPlaying,
                                size: 18,
                                color: colors.secondaryAccent,
                              ),
                            ),
                          ),
                      ],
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
                              color: isActive
                                  ? colors.secondaryAccent
                                  : colors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 3.h),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  track.artist,
                                  style: textTheme.bodyMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (disabled) ...[
                                SizedBox(width: 6.w),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.favorite.withValues(
                                      alpha: 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Preview unavailable',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.favorite,
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (trailing != null)
                      trailing!
                    else if (showFavoriteButton)
                      FavoriteButton(
                        isFavorite: isFavorite,
                        onPressed: () {
                          ref
                              .read(favoritesProvider.notifier)
                              .toggleFavorite(track);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

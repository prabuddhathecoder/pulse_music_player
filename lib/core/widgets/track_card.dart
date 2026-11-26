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

/// Large square artwork card used inside the Home horizontal discovery carousel.
class TrackCard extends ConsumerWidget {
  const TrackCard({
    super.key,
    required this.track,
    required this.onTap,
    this.width,
  });

  final Track track;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;
    final isActive = ref.watch(isTrackActiveProvider(track.id));
    final isPlaying = ref.watch(isTrackCurrentlyPlayingProvider(track.id));
    final isFavorite = ref.watch(isTrackFavoriteProvider(track.id));

    final cardWidth = width ?? 156.w.clamp(132.0, 200.0);
    final disabled = !track.hasPreview;

    return Semantics(
      button: true,
      enabled: !disabled,
      label:
          '${track.title} by ${track.artist}'
          '${disabled ? ', preview unavailable' : ''}',
      child: Opacity(
        opacity: disabled ? 0.55 : 1.0,
        child: InkWell(
          onTap: disabled ? null : onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Container(
            width: cardWidth,
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: isActive ? colors.cardElevated : colors.card,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: isActive
                    ? colors.accent.withValues(alpha: 0.7)
                    : colors.border,
                width: isActive ? 1.4 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ArtworkImage(
                      imageUrl: track.artworkForSize(400),
                      size: cardWidth - 20.w,
                      borderRadius: AppSpacing.radiusMd,
                      semanticLabel: '${track.title} album art',
                    ),
                    if (isActive)
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: EqualizerIndicator(
                            isPlaying: isPlaying,
                            size: 14,
                            color: colors.secondaryAccent,
                          ),
                        ),
                      )
                    else if (!disabled)
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.65),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                        ),
                        child: FavoriteButton(
                          isFavorite: isFavorite,
                          iconSize: 18,
                          onPressed: () {
                            ref
                                .read(favoritesProvider.notifier)
                                .toggleFavorite(track);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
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
                SizedBox(height: 2.h),
                Text(
                  disabled ? 'Preview unavailable' : track.artist,
                  style: textTheme.bodySmall?.copyWith(
                    color: disabled ? colors.favorite : colors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../features/player/presentation/providers/player_provider.dart';
import '../../shared/models/player_state.dart';
import 'artwork_image.dart';
import 'play_pause_button.dart';

/// Global persistent Mini Player docked above the bottom navigation bar.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final track = playerState.currentTrack;
    if (track == null) return const SizedBox.shrink();

    final ambientColor = ref.watch(playerAmbientColorProvider);
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;
    final accent = ambientColor ?? colors.accent;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.vXxs,
      ),
      child: Semantics(
        button: true,
        label:
            'Now playing ${track.title} by ${track.artist}. Tap to open player.',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/now-playing'),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(colors.cardElevated, accent, 0.16)!,
                    colors.surface,
                  ],
                ),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 8.h,
                      ),
                      child: Row(
                        children: [
                          Hero(
                            tag: 'now-playing-artwork',
                            child: ArtworkImage(
                              imageUrl: track.artworkForSize(200),
                              size: 46.w.clamp(42.0, 52.0),
                              borderRadius: AppSpacing.radiusSm,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  track.title,
                                  style: textTheme.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 2),
                                Text(
                                  playerState.status == PlaybackStatus.error
                                      ? (playerState.errorMessage ??
                                            'Playback error')
                                      : track.artist,
                                  style: textTheme.bodySmall?.copyWith(
                                    color:
                                        playerState.status ==
                                            PlaybackStatus.error
                                        ? colors.favorite
                                        : colors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 6.w),
                          PlayPauseButton(
                            isPlaying: playerState.isPlaying,
                            isLoading: playerState.isLoading,
                            size: 48,
                            iconSize: 24,
                            accentColor: accent,
                            onPressed: () {
                              ref
                                  .read(playerProvider.notifier)
                                  .togglePlayPause();
                            },
                          ),
                        ],
                      ),
                    ),
                    // Thin progress line along the bottom edge
                    SizedBox(
                      height: 3,
                      width: double.infinity,
                      child: LinearProgressIndicator(
                        value: playerState.isLoading
                            ? null
                            : playerState.progress,
                        backgroundColor: colors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.secondaryAccent,
                        ),
                      ),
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

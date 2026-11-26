import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/artwork_image.dart';
import '../../../../core/widgets/custom_seek_bar.dart';
import '../../../../core/widgets/gradient_container.dart';
import '../../../../core/widgets/play_pause_button.dart';
import '../../../../shared/models/repeat_mode.dart';
import '../../../../shared/providers/favorites_provider.dart';
import '../providers/player_provider.dart';

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> {
  double _dragOffsetY = 0.0;

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (details.primaryDelta != null && details.primaryDelta! > 0) {
      setState(() => _dragOffsetY += details.primaryDelta!);
    }
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffsetY > 110 || (details.primaryVelocity ?? 0) > 350) {
      if (mounted) context.pop();
    } else {
      setState(() => _dragOffsetY = 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerProvider);
    final track = playerState.currentTrack;
    final ambientColor = ref.watch(playerAmbientColorProvider);
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;
    final activeAccent = ambientColor ?? colors.accent;

    if (track == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            onPressed: () => context.pop(),
            tooltip: 'Dismiss',
          ),
        ),
        body: const Center(child: Text('No track loaded')),
      );
    }

    final isFavorite = ref.watch(isTrackFavoriteProvider(track.id));
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final isLandscape = screenWidth > screenHeight;
    final artworkSize = isLandscape
        ? (screenHeight * 0.45).clamp(140.0, 240.0)
        : (screenWidth - 48.w).clamp(180.0, 340.0);

    return Scaffold(
      body: GestureDetector(
        onVerticalDragUpdate: _onVerticalDragUpdate,
        onVerticalDragEnd: _onVerticalDragEnd,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          transform: Matrix4.translationValues(0, _dragOffsetY, 0),
          child: GradientContainer(
            colors: [
              activeAccent.withValues(alpha: 0.38),
              colors.surface,
              colors.background,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            duration: const Duration(milliseconds: 650),
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.vXs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Header ──────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Semantics(
                          button: true,
                          label: 'Swipe down to dismiss',
                          child: InkResponse(
                            onTap: () => context.pop(),
                            child: const SizedBox(
                              width: 48,
                              height: 48,
                              child: Center(
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Flexible(
                          child: Column(
                            children: [
                              Text(
                                'PLAYING FROM QUEUE',
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 10.sp,
                                  letterSpacing: 1.4,
                                  color: colors.textMuted,
                                ),
                              ),
                              Text(
                                track.album,
                                style: textTheme.labelMedium?.copyWith(
                                  color: colors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: 'View play queue',
                          child: Tooltip(
                            message: 'Queue',
                            child: InkResponse(
                              onTap: () {
                                context.pop();
                                context.go('/library');
                              },
                              child: const SizedBox(
                                width: 48,
                                height: 48,
                                child: Center(
                                  child: Icon(Icons.queue_music_rounded),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: AppSpacing.vMd),

                    // ── Large Album Artwork ──────────────────────
                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXl,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: activeAccent.withValues(alpha: 0.35),
                              blurRadius: 36,
                              offset: const Offset(0, 18),
                            ),
                          ],
                        ),
                        child: Hero(
                          tag: 'now-playing-artwork',
                          child: ArtworkImage(
                            imageUrl: track.artworkForSize(600),
                            size: artworkSize,
                            borderRadius: AppSpacing.radiusXl,
                            semanticLabel: '${track.title} artwork',
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.vMd),

                    // ── Title + Artist + Favorite ────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                track.artist,
                                style: textTheme.titleMedium?.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w400,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Semantics(
                          button: true,
                          toggled: isFavorite,
                          label: isFavorite
                              ? 'Remove from favorites'
                              : 'Add to favorites',
                          child: InkResponse(
                            onTap: () {
                              ref
                                  .read(favoritesProvider.notifier)
                                  .toggleFavorite(track);
                            },
                            radius: 24,
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Center(
                                child: Icon(
                                  isFavorite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 28,
                                  color: isFavorite
                                      ? colors.favorite
                                      : colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: AppSpacing.vSm),

                    // ── Seek Bar ─────────────────────────────────
                    CustomSeekBar(
                      position: playerState.position,
                      duration: playerState.duration,
                      accentColor: activeAccent,
                      onSeek: (pos) =>
                          ref.read(playerProvider.notifier).seek(pos),
                    ),

                    SizedBox(height: AppSpacing.vSm),

                    // ── Playback Controls ─────────────────────────
                    // Use LayoutBuilder to adapt icon sizes on tiny screens (320dp/1.3x)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 320;
                        final ppSize = compact ? 54.0 : 68.w.clamp(60.0, 80.0);
                        final skipSize = compact ? 26.0 : 34.0;
                        final auxIconSize = compact ? 18.0 : 22.0;
                        final auxMinSize = compact ? 36.0 : 44.0;

                        Widget auxBtn(
                          IconData icon,
                          String label,
                          String tip,
                          VoidCallback fn, {
                          Color? color,
                        }) {
                          return Semantics(
                            button: true,
                            label: label,
                            child: Tooltip(
                              message: tip,
                              child: InkResponse(
                                onTap: fn,
                                radius: auxMinSize / 2 + 4,
                                child: SizedBox(
                                  width: auxMinSize,
                                  height: auxMinSize,
                                  child: Center(
                                    child: Icon(
                                      icon,
                                      size: auxIconSize,
                                      color: color ?? colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }

                        Widget skipBtn(
                          IconData icon,
                          String label,
                          VoidCallback fn,
                        ) {
                          return Semantics(
                            button: true,
                            label: label,
                            child: InkResponse(
                              onTap: fn,
                              radius: 28,
                              child: SizedBox(
                                width: compact ? 40 : 48,
                                height: compact ? 40 : 48,
                                child: Center(
                                  child: Icon(
                                    icon,
                                    size: skipSize,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            auxBtn(
                              Icons.shuffle_rounded,
                              playerState.shuffleEnabled
                                  ? 'Shuffle on'
                                  : 'Shuffle off',
                              'Shuffle',
                              () => ref
                                  .read(playerProvider.notifier)
                                  .toggleShuffle(),
                              color: playerState.shuffleEnabled
                                  ? colors.secondaryAccent
                                  : colors.textMuted,
                            ),
                            skipBtn(
                              Icons.skip_previous_rounded,
                              'Previous track',
                              () =>
                                  ref.read(playerProvider.notifier).previous(),
                            ),
                            PlayPauseButton(
                              isPlaying: playerState.isPlaying,
                              isLoading: playerState.isLoading,
                              size: ppSize,
                              iconSize: compact ? 28 : 34,
                              accentColor: activeAccent,
                              onPressed: () => ref
                                  .read(playerProvider.notifier)
                                  .togglePlayPause(),
                            ),
                            skipBtn(
                              Icons.skip_next_rounded,
                              'Next track',
                              () => ref.read(playerProvider.notifier).next(),
                            ),
                            auxBtn(
                              _repeatIcon(playerState.repeatMode),
                              playerState.repeatMode.label,
                              playerState.repeatMode.label,
                              () => ref
                                  .read(playerProvider.notifier)
                                  .cycleRepeatMode(),
                              color:
                                  playerState.repeatMode != PulseRepeatMode.off
                                  ? colors.secondaryAccent
                                  : colors.textMuted,
                            ),
                          ],
                        );
                      },
                    ),

                    SizedBox(height: AppSpacing.vMd),

                    // ── Required attribution ──────────────────────
                    Text(
                      'Previews provided courtesy of iTunes',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textMuted.withValues(alpha: 0.8),
                        fontSize: 11.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: AppSpacing.vSm),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _repeatIcon(PulseRepeatMode mode) {
    return mode == PulseRepeatMode.one
        ? Icons.repeat_one_rounded
        : Icons.repeat_rounded;
  }
}

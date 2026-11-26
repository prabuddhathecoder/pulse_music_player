import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/gradient_container.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/staggered_item.dart';
import '../../../../core/widgets/track_card.dart';
import '../../../../core/widgets/track_list_tile.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../player/presentation/providers/player_provider.dart';
import '../../data/home_repository.dart';
import '../providers/home_provider.dart';
import '../widgets/home_loading_skeleton.dart';

/// Home / Discover screen with time-of-day mood header, carousel, and track feed.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greetingForHour(int hour) {
    if (hour >= 5 && hour < 12) return 'Good morning';
    if (hour >= 12 && hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;

    final now = DateTime.now();
    final greeting = _greetingForHour(now.hour);
    final moodTint = AppColors.moodAccentForHour(now.hour);
    final selectedMood = ref.watch(homeProvider.notifier).selectedMood;

    // Scale carousel container cleanly when system text size increases up to 1.3x+
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final cardWidth = 156.w.clamp(132.0, 200.0);
    final carouselHeight =
        (cardWidth + 56) + (textScale > 1.0 ? (textScale - 1.0) * 34 : 0);

    return Scaffold(
      body: RefreshIndicator(
        color: colors.secondaryAccent,
        backgroundColor: colors.surface,
        onRefresh: () => ref.read(homeProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: GradientContainer(
                colors: [moodTint.withValues(alpha: 0.22), colors.background],
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.vMd,
                      AppSpacing.md,
                      AppSpacing.vSm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PULSE',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: colors.secondaryAccent,
                                      letterSpacing: 2.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    greeting,
                                    style: textTheme.headlineMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            AppIconButton(
                              icon: themeMode == ThemeMode.dark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                              semanticLabel: themeMode == ThemeMode.dark
                                  ? 'Switch to light theme'
                                  : 'Switch to dark theme',
                              tooltip: themeMode == ThemeMode.dark
                                  ? 'Light theme'
                                  : 'Dark theme',
                              backgroundColor: colors.card.withValues(
                                alpha: 0.7,
                              ),
                              onPressed: () {
                                ref.read(themeModeProvider.notifier).toggle();
                              },
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.vMd),
                        SizedBox(
                          height: 42,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: HomeRepository.moods.length,
                            separatorBuilder: (_, _) => SizedBox(width: 8.w),
                            itemBuilder: (context, index) {
                              final mood = HomeRepository.moods[index];
                              final isSelected = mood == selectedMood;
                              return ChoiceChip(
                                label: Text(mood),
                                selected: isSelected,
                                onSelected: (_) {
                                  ref
                                      .read(homeProvider.notifier)
                                      .selectMood(mood);
                                },
                                selectedColor: colors.accent,
                                backgroundColor: colors.card,
                                side: BorderSide(
                                  color: isSelected
                                      ? colors.accent
                                      : colors.border,
                                ),
                                labelStyle: textTheme.labelMedium?.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : colors.textSecondary,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            homeAsync.when(
              loading: () =>
                  const SliverToBoxAdapter(child: HomeLoadingSkeleton()),
              error: (error, _) {
                final message = error is AppApiException
                    ? error.message
                    : 'Unable to load music right now. Please try again.';
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorStateWidget(
                    title: 'Could not reach iTunes',
                    message: message,
                    onRetry: () => ref.read(homeProvider.notifier).refresh(),
                  ),
                );
              },
              data: (data) {
                if (data.featuredTracks.isEmpty &&
                    data.trendingTracks.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateWidget(
                      icon: Icons.music_off_rounded,
                      title: 'No tracks found',
                      subtitle: 'Pull to refresh or switch your mood filter.',
                      actionLabel: 'Refresh',
                      onAction: () => ref.read(homeProvider.notifier).refresh(),
                    ),
                  );
                }

                return SliverMainAxisGroup(
                  slivers: [
                    if (data.featuredTracks.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: AppSpacing.vSm),
                            const SectionHeader(
                              title: 'Discover Your Sound',
                              subtitle:
                                  'Tap any artwork to stream a 30s preview',
                            ),
                            SizedBox(height: AppSpacing.vSm),
                            SizedBox(
                              height: carouselHeight,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                                itemCount: data.featuredTracks.length,
                                separatorBuilder: (_, _) =>
                                    SizedBox(width: AppSpacing.sm),
                                itemBuilder: (context, index) {
                                  final track = data.featuredTracks[index];
                                  return TrackCard(
                                    track: track,
                                    width: cardWidth,
                                    onTap: () {
                                      ref
                                          .read(playerProvider.notifier)
                                          .playFromList(
                                            data.featuredTracks,
                                            index,
                                          );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (data.trendingTracks.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: AppSpacing.vLg),
                            const SectionHeader(
                              title: 'Trending Now',
                              subtitle: 'Curated rotation for this session',
                            ),
                            SizedBox(height: AppSpacing.vXs),
                          ],
                        ),
                      ),
                      SliverList.builder(
                        itemCount: data.trendingTracks.length,
                        itemBuilder: (context, index) {
                          final track = data.trendingTracks[index];
                          return StaggeredItem(
                            index: index,
                            child: TrackListTile(
                              track: track,
                              index: index,
                              onTap: () {
                                ref
                                    .read(playerProvider.notifier)
                                    .playFromList(data.trendingTracks, index);
                              },
                            ),
                          );
                        },
                      ),
                    ],
                    SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

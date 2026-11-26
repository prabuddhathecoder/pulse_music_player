import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/queue_track_tile.dart';
import '../../../../core/widgets/staggered_item.dart';
import '../../../../core/widgets/track_list_tile.dart';
import '../../../../shared/providers/favorites_provider.dart';
import '../../../player/presentation/providers/player_provider.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Library', style: textTheme.headlineMedium),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: colors.accent,
          indicatorWeight: 3,
          labelColor: colors.textPrimary,
          unselectedLabelColor: colors.textMuted,
          labelStyle: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: textTheme.titleMedium,
          dividerColor: colors.border,
          tabs: const [
            Tab(text: 'Favorites'),
            Tab(text: 'Play Queue'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFavoritesTab(colors),
          _buildQueueTab(colors, textTheme),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab(PulseThemeColors colors) {
    final favorites = ref.watch(favoritesProvider);

    if (favorites.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.favorite_border_rounded,
        title: 'No Favorites Yet',
        subtitle:
            'Tap the heart icon on any song to save it here for instant offline access and playback.',
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(top: AppSpacing.vSm, bottom: 24.h),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final track = favorites[index];
        return StaggeredItem(
          index: index,
          child: TrackListTile(
            track: track,
            index: index,
            onTap: () {
              // Rule 1: Selected list becomes the queue, starting at that song
              ref.read(playerProvider.notifier).playFromList(favorites, index);
            },
          ),
        );
      },
    );
  }

  Widget _buildQueueTab(PulseThemeColors colors, TextTheme textTheme) {
    final playerState = ref.watch(playerProvider);
    final queue = playerState.queue;

    if (queue.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.queue_music_rounded,
        title: 'Queue is Empty',
        subtitle:
            'Tap any song from Discover, Search, or Favorites to start playing.',
      );
    }

    final hasUpcoming = playerState.upcomingTracks.isNotEmpty;

    return Column(
      children: [
        if (hasUpcoming)
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.vXs,
              AppSpacing.md,
              0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${queue.length} Tracks in Queue',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    ref.read(playerProvider.notifier).clearUpcoming();
                  },
                  icon: const Icon(Icons.clear_all_rounded, size: 18),
                  label: const Text('Clear Upcoming'),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.textMuted,
                    minimumSize: const Size(48, 48),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            padding: EdgeInsets.only(
              top: AppSpacing.vXs,
              bottom: 24.h,
              left: AppSpacing.md,
              right: AppSpacing.md,
            ),
            itemCount: queue.length,
            onReorderItem: (oldIndex, newIndex) {
              ref
                  .read(playerProvider.notifier)
                  .reorderQueue(oldIndex, newIndex);
            },
            itemBuilder: (context, index) {
              final track = queue[index];
              final isCurrent = index == playerState.currentIndex;

              return Dismissible(
                key: ValueKey('queue_${track.id}_$index'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.only(right: 20.w),
                  decoration: BoxDecoration(
                    color: colors.favorite.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    Icons.delete_sweep_rounded,
                    color: colors.favorite,
                    size: 24,
                  ),
                ),
                onDismissed: (_) {
                  ref.read(playerProvider.notifier).removeFromQueue(index);
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: QueueTrackTile(
                    track: track,
                    queueIndex: index,
                    isCurrent: isCurrent,
                    isPlaying: playerState.isPlaying,
                    onTap: () {
                      ref.read(playerProvider.notifier).jumpToQueueIndex(index);
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

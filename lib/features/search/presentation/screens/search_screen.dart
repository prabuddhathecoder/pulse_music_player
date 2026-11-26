import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/search_field.dart';
import '../../../../core/widgets/shimmer_placeholder.dart';
import '../../../../core/widgets/staggered_item.dart';
import '../../../../core/widgets/track_list_tile.dart';
import '../../../player/presentation/providers/player_provider.dart';
import '../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller;
  late final Debouncer _debouncer;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _debouncer = Debouncer(delay: const Duration(milliseconds: 400));
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debouncer.run(() {
      ref.read(searchProvider.notifier).search(query);
    });
  }

  void _executeSearch(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: query.length),
    );
    _debouncer.cancel();
    ref.read(searchProvider.notifier).search(query);
  }

  void _clearSearch() {
    _controller.clear();
    _debouncer.cancel();
    ref.read(searchProvider.notifier).search('');
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final colors = context.pulseColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.vSm,
                AppSpacing.md,
                AppSpacing.vXs,
              ),
              child: SearchField(
                controller: _controller,
                onChanged: _onQueryChanged,
                onClear: _clearSearch,
                onSubmitted: _executeSearch,
              ),
            ),
            Expanded(child: _buildBody(searchState, colors, textTheme)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    SearchState state,
    PulseThemeColors colors,
    TextTheme textTheme,
  ) {
    switch (state.status) {
      case SearchStatus.idle:
        return _buildIdleState(state, colors, textTheme);

      case SearchStatus.loading:
        return _buildLoadingShimmer();

      case SearchStatus.empty:
        return EmptyStateWidget(
          icon: Icons.search_off_rounded,
          title: 'No results found',
          subtitle:
              'We couldn\'t find any matches for "${state.query}". Try another artist or song.',
        );

      case SearchStatus.error:
        return ErrorStateWidget(
          title: 'Search failed',
          message: state.errorMessage ?? 'Check your connection and try again.',
          onRetry: () => ref.read(searchProvider.notifier).retry(),
        );

      case SearchStatus.results:
        return ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(top: AppSpacing.vXs, bottom: 24.h),
          itemCount: state.results.length,
          itemBuilder: (context, index) {
            final track = state.results[index];
            return StaggeredItem(
              index: index,
              child: TrackListTile(
                track: track,
                index: index,
                onTap: () {
                  ref
                      .read(playerProvider.notifier)
                      .playFromList(state.results, index);
                },
              ),
            );
          },
        );
    }
  }

  Widget _buildIdleState(
    SearchState state,
    PulseThemeColors colors,
    TextTheme textTheme,
  ) {
    if (state.recentSearches.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.travel_explore_rounded,
                size: 56.w.clamp(44.0, 72.0),
                color: colors.textMuted.withValues(alpha: 0.5),
              ),
              SizedBox(height: AppSpacing.vSm),
              Text(
                'Explore Millions of Songs',
                style: textTheme.titleMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.vXxs),
              Text(
                'Type an artist, song title, or album above',
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.vSm,
      ),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Searches', style: textTheme.titleMedium),
            TextButton(
              onPressed: () {
                ref.read(searchProvider.notifier).clearRecentSearches();
              },
              style: TextButton.styleFrom(
                foregroundColor: colors.textMuted,
                minimumSize: const Size(48, 48),
              ),
              child: const Text('Clear All'),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.vXs),
        ...state.recentSearches.map((query) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 3.h),
            child: Material(
              color: colors.card,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: InkWell(
                onTap: () => _executeSearch(query),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 10.h,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 20,
                        color: colors.textSecondary,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          query,
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AppIconButton(
                        icon: Icons.close_rounded,
                        iconSize: 18,
                        semanticLabel: 'Remove $query from recent searches',
                        color: colors.textMuted,
                        onPressed: () {
                          ref
                              .read(searchProvider.notifier)
                              .removeRecentSearch(query);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.vSm,
      ),
      itemCount: 8,
      itemBuilder: (_, _) => Padding(
        padding: EdgeInsets.symmetric(vertical: 5.h),
        child: ShimmerPlaceholder(
          width: double.infinity,
          height: 68,
          borderRadius: AppSpacing.radiusMd,
        ),
      ),
    );
  }
}

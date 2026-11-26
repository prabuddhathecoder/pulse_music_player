import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/core_providers.dart';
import '../../data/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(ref.watch(itunesApiClientProvider));
});

/// Manages Home discovery state, mood switching, and pull-to-refresh.
class HomeNotifier extends AsyncNotifier<HomeDiscoveryResult> {
  String _selectedMood = HomeRepository.moods.first;

  String get selectedMood => _selectedMood;

  @override
  Future<HomeDiscoveryResult> build() {
    return ref.read(homeRepositoryProvider).fetchDiscovery(mood: _selectedMood);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(homeRepositoryProvider)
          .fetchDiscovery(mood: _selectedMood, forceRefresh: true),
    );
  }

  Future<void> selectMood(String mood) async {
    if (_selectedMood == mood && state.hasValue) return;
    _selectedMood = mood;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(homeRepositoryProvider).fetchDiscovery(mood: mood),
    );
  }
}

final homeProvider = AsyncNotifierProvider<HomeNotifier, HomeDiscoveryResult>(
  HomeNotifier.new,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/track.dart';
import 'core_providers.dart';

/// Manages persisted favorite tracks across the entire app.
class FavoritesNotifier extends Notifier<List<Track>> {
  @override
  List<Track> build() {
    return ref.read(persistenceServiceProvider).loadFavorites();
  }

  bool isFavorite(int trackId) {
    return state.any((track) => track.id == trackId);
  }

  Future<void> toggleFavorite(Track track) async {
    final exists = isFavorite(track.id);
    final updated = exists
        ? state.where((t) => t.id != track.id).toList()
        : [track, ...state];
    state = updated;
    await ref.read(persistenceServiceProvider).saveFavorites(updated);
  }

  Future<void> removeFavorite(int trackId) async {
    final updated = state.where((t) => t.id != trackId).toList();
    state = updated;
    await ref.read(persistenceServiceProvider).saveFavorites(updated);
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<Track>>(
  FavoritesNotifier.new,
);

/// Selective provider so individual track rows only rebuild when their own favorite status changes.
final isTrackFavoriteProvider = Provider.family<bool, int>((ref, trackId) {
  return ref.watch(
    favoritesProvider.select((list) => list.any((t) => t.id == trackId)),
  );
});

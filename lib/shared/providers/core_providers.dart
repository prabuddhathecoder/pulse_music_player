import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client.dart';
import '../../core/services/artwork_color_service.dart';
import '../../core/services/audio_player_service.dart';
import '../../core/services/persistence_service.dart';

/// Must be overridden in `ProviderScope` during bootstrap or tests.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final persistenceServiceProvider = Provider<PersistenceService>((ref) {
  return PersistenceService(ref.watch(sharedPreferencesProvider));
});

final itunesApiClientProvider = Provider<ItunesApiClient>((ref) {
  return ItunesApiClient();
});

final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = JustAudioPlayerService();
  ref.onDispose(service.dispose);
  return service;
});

final artworkColorServiceProvider = Provider<ArtworkColorService>((ref) {
  return ArtworkColorService();
});

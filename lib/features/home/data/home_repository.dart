import '../../../core/network/dio_client.dart';
import '../../../shared/models/track.dart';

/// Encapsulates Home discovery sections fetched from iTunes.
class HomeDiscoveryResult {
  const HomeDiscoveryResult({
    required this.featuredTracks,
    required this.trendingTracks,
    required this.mood,
  });

  final List<Track> featuredTracks;
  final List<Track> trendingTracks;
  final String mood;
}

/// Curated mood queries mapped to minimal iTunes API calls to stay well within rate limits.
class HomeRepository {
  HomeRepository(this._apiClient);

  final ItunesApiClient _apiClient;

  static const List<String> moods = [
    'For You',
    'Chill',
    'Electronic',
    'Acoustic',
    'Bollywood',
  ];

  static const Map<String, (String, String)> _moodTerms = {
    'For You': ('coldplay taylor swift', 'arijit singh the weeknd'),
    'Chill': ('lofi chill beats', 'john mayer norah jones'),
    'Electronic': ('daft punk fred again', 'odesza disclosure'),
    'Acoustic': ('ed sheeran acoustic', 'bon iver passenger'),
    'Bollywood': ('arijit singh', 'pritam shreya ghoshal'),
  };

  Future<HomeDiscoveryResult> fetchDiscovery({
    String mood = 'For You',
    bool forceRefresh = false,
  }) async {
    final terms = _moodTerms[mood] ?? _moodTerms['For You']!;

    final results = await Future.wait([
      _apiClient.searchSongs(
        term: terms.$1,
        limit: 15,
        forceRefresh: forceRefresh,
      ),
      _apiClient.searchSongs(
        term: terms.$2,
        limit: 20,
        forceRefresh: forceRefresh,
      ),
    ]);

    final featured = results[0];
    final featuredIds = featured.map((t) => t.id).toSet();
    final trending = results[1]
        .where((track) => !featuredIds.contains(track.id))
        .toList();

    return HomeDiscoveryResult(
      featuredTracks: featured,
      trendingTracks: trending.isNotEmpty ? trending : results[1],
      mood: mood,
    );
  }
}

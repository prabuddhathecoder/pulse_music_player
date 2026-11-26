import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/persistence_service.dart';
import '../../../../shared/models/track.dart';
import '../../../../shared/providers/core_providers.dart';

/// Represents distinct states of the Search screen.
enum SearchStatus { idle, loading, results, empty, error }

class SearchState {
  const SearchState({
    this.status = SearchStatus.idle,
    this.query = '',
    this.results = const [],
    this.recentSearches = const [],
    this.errorMessage,
  });

  final SearchStatus status;
  final String query;
  final List<Track> results;
  final List<String> recentSearches;
  final String? errorMessage;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<Track>? results,
    List<String>? recentSearches,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      results: results ?? this.results,
      recentSearches: recentSearches ?? this.recentSearches,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SearchNotifier extends Notifier<SearchState> {
  late final ItunesApiClient _apiClient;
  late final PersistenceService _persistence;

  CancelToken? _cancelToken;
  int _latestRequestId = 0;

  @override
  SearchState build() {
    _apiClient = ref.watch(itunesApiClientProvider);
    _persistence = ref.watch(persistenceServiceProvider);

    final recents = _persistence.loadRecentSearches();
    return SearchState(recentSearches: recents);
  }

  /// Initiates search for [query]. Cancels prior requests and ensures
  /// older out-of-order responses never overwrite newer query results.
  Future<void> search(String rawQuery) async {
    final trimmed = rawQuery.trim();

    if (trimmed.isEmpty) {
      _cancelToken?.cancel('Query cleared');
      _cancelToken = null;
      _latestRequestId++;
      state = state.copyWith(
        status: SearchStatus.idle,
        query: '',
        results: const [],
        clearError: true,
      );
      return;
    }

    _cancelToken?.cancel('New search query');
    _cancelToken = CancelToken();

    final requestId = ++_latestRequestId;

    state = state.copyWith(
      status: SearchStatus.loading,
      query: trimmed,
      clearError: true,
    );

    try {
      final tracks = await _apiClient.searchSongs(
        term: trimmed,
        limit: 30,
        cancelToken: _cancelToken,
      );

      // Verify that this response corresponds to the latest requested search
      if (requestId != _latestRequestId) return;

      if (tracks.isEmpty) {
        state = state.copyWith(status: SearchStatus.empty, results: const []);
      } else {
        _recordRecentSearch(trimmed);
        state = state.copyWith(status: SearchStatus.results, results: tracks);
      }
    } on RequestCancelledException {
      // Do nothing: request superseded by a newer query
    } on AppApiException catch (e) {
      if (requestId != _latestRequestId) return;
      state = state.copyWith(
        status: SearchStatus.error,
        errorMessage: e.message,
      );
    } catch (_) {
      if (requestId != _latestRequestId) return;
      state = state.copyWith(
        status: SearchStatus.error,
        errorMessage: 'Unable to complete search. Check your connection.',
      );
    }
  }

  void _recordRecentSearch(String query) {
    final existing = List<String>.from(state.recentSearches);
    existing.removeWhere((item) => item.toLowerCase() == query.toLowerCase());
    existing.insert(0, query);
    final limited = existing.take(5).toList();

    state = state.copyWith(recentSearches: limited);
    _persistence.saveRecentSearches(limited);
  }

  void removeRecentSearch(String query) {
    final updated = List<String>.from(state.recentSearches)
      ..removeWhere((item) => item.toLowerCase() == query.toLowerCase());

    state = state.copyWith(recentSearches: updated);
    _persistence.saveRecentSearches(updated);
  }

  void clearRecentSearches() {
    state = state.copyWith(recentSearches: const []);
    _persistence.saveRecentSearches(const []);
  }

  void retry() {
    if (state.query.isNotEmpty) {
      search(state.query);
    }
  }
}

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

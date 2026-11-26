import 'package:dio/dio.dart';

import '../../shared/models/track.dart';
import 'api_exceptions.dart';
import 'itunes_response_parser.dart';

class _CacheEntry {
  _CacheEntry({required this.tracks, required this.cachedAt});

  final List<Track> tracks;
  final DateTime cachedAt;
}

/// HTTP client wrapping Dio for iTunes Search API with caching and safe error mapping.
class ItunesApiClient {
  ItunesApiClient({
    Dio? dio,
    // ignore: prefer_initializing_formals
    Duration cacheTtl = const Duration(minutes: 10),
  }) : _cacheTtl = cacheTtl,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: 'https://itunes.apple.com',
               connectTimeout: const Duration(seconds: 12),
               receiveTimeout: const Duration(seconds: 12),
               sendTimeout: const Duration(seconds: 12),
               responseType: ResponseType.plain,
               headers: const {
                 'Accept': 'application/json, text/javascript, */*; q=0.01',
               },
             ),
           );

  final Dio _dio;
  final Duration _cacheTtl;
  final Map<String, _CacheEntry> _cache = {};

  /// Searches iTunes songs for [term].
  /// Uses a short-lived memory cache to stay comfortably below iTunes' ~20 req/min limit.
  Future<List<Track>> searchSongs({
    required String term,
    int limit = 25,
    CancelToken? cancelToken,
    bool forceRefresh = false,
  }) async {
    final normalized = term.trim().toLowerCase();
    if (normalized.isEmpty) return const [];

    final cacheKey = '$normalized::$limit';
    if (!forceRefresh) {
      final cached = _cache[cacheKey];
      if (cached != null &&
          DateTime.now().difference(cached.cachedAt) < _cacheTtl) {
        return cached.tracks;
      }
    }

    try {
      final response = await _dio.get<String>(
        '/search',
        queryParameters: {
          'term': term.trim(),
          'entity': 'song',
          'media': 'music',
          'limit': limit,
        },
        cancelToken: cancelToken,
      );

      final statusCode = response.statusCode ?? 500;
      if (statusCode == 403 || statusCode == 429) {
        throw const RateLimitException();
      }
      if (statusCode < 200 || statusCode >= 300) {
        throw ServerApiException(
          'iTunes returned status $statusCode. Please try again.',
          statusCode: statusCode,
        );
      }

      final tracks = ItunesResponseParser.parseTracks(response.data);
      _cache[cacheKey] = _CacheEntry(tracks: tracks, cachedAt: DateTime.now());
      return tracks;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        throw const RequestCancelledException();
      }
      if (e.response?.statusCode == 403 || e.response?.statusCode == 429) {
        throw const RateLimitException();
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw const TimeoutApiException();
      }
      if (e.type == DioExceptionType.connectionError) {
        throw const NetworkException();
      }
      if (e.response != null) {
        throw ServerApiException(
          'Server error (${e.response?.statusCode}). Please try again.',
          statusCode: e.response?.statusCode,
        );
      }
      throw const NetworkException();
    } on AppApiException {
      rethrow;
    } catch (_) {
      throw const ParsingException();
    }
  }

  void clearCache() {
    _cache.clear();
  }
}

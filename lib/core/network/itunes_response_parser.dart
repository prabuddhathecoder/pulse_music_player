import 'dart:convert';

import '../../shared/models/track.dart';
import 'api_exceptions.dart';

/// Safely decodes iTunes Search API payloads, including `text/javascript` bodies.
class ItunesResponseParser {
  ItunesResponseParser._();

  static List<Track> parseTracks(dynamic rawData) {
    if (rawData == null) return const [];

    dynamic decoded = rawData;
    if (rawData is String) {
      final trimmed = rawData.trim();
      if (trimmed.isEmpty) return const [];
      try {
        decoded = jsonDecode(trimmed);
      } on FormatException {
        throw const ParsingException('Received malformed JSON from iTunes.');
      }
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ParsingException(
        'Unexpected response structure from iTunes.',
      );
    }

    final results = decoded['results'];
    if (results == null) return const [];
    if (results is! List) {
      throw const ParsingException('Unexpected results list format.');
    }

    final tracks = <Track>[];
    final seenIds = <int>{};

    for (final item in results) {
      if (item is Map<String, dynamic>) {
        final track = Track.fromItunesJson(item);
        if (seenIds.add(track.id)) {
          tracks.add(track);
        }
      } else if (item is Map) {
        final map = Map<String, dynamic>.from(item);
        final track = Track.fromItunesJson(map);
        if (seenIds.add(track.id)) {
          tracks.add(track);
        }
      }
    }

    return tracks;
  }
}

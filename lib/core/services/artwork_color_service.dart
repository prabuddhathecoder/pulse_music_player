import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Extracts and caches an ambient accent color from album artwork using Material 3.
class ArtworkColorService {
  final Map<String, Color> _cache = {};

  Future<Color?> extractAccentColor(
    String? artworkUrl, {
    Brightness brightness = Brightness.dark,
  }) async {
    if (artworkUrl == null || artworkUrl.isEmpty) return null;

    final cacheKey = '${artworkUrl}_${brightness.name}';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }

    try {
      final scheme = await ColorScheme.fromImageProvider(
        provider: CachedNetworkImageProvider(artworkUrl),
        brightness: brightness,
      );
      final color = scheme.primary;
      _cache[cacheKey] = color;
      return color;
    } catch (_) {
      return null;
    }
  }
}

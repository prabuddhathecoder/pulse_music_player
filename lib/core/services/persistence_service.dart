import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/models/repeat_mode.dart';
import '../../shared/models/track.dart';

/// Handles local persistence for favorites, recent searches, and player preferences.
class PersistenceService {
  PersistenceService(this._prefs);

  final SharedPreferences _prefs;

  static const _favoritesKey = 'pulse_favorites_v1';
  static const _recentSearchesKey = 'pulse_recent_searches_v1';
  static const _repeatModeKey = 'pulse_repeat_mode_v1';
  static const _shuffleKey = 'pulse_shuffle_enabled_v1';
  static const _isDarkModeKey = 'pulse_is_dark_mode_v1';

  List<Track> loadFavorites() {
    try {
      final raw = _prefs.getString(_favoritesKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => Track.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveFavorites(List<Track> tracks) async {
    try {
      final encoded = jsonEncode(tracks.map((t) => t.toJson()).toList());
      await _prefs.setString(_favoritesKey, encoded);
    } catch (_) {
      // Non-fatal: keep app running even if local storage fails.
    }
  }

  List<String> loadRecentSearches() {
    try {
      final list = _prefs.getStringList(_recentSearchesKey);
      if (list == null) return const [];
      return list.where((e) => e.trim().isNotEmpty).take(5).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveRecentSearches(List<String> queries) async {
    try {
      await _prefs.setStringList(_recentSearchesKey, queries.take(5).toList());
    } catch (_) {}
  }

  PulseRepeatMode loadRepeatMode() {
    try {
      final index = _prefs.getInt(_repeatModeKey) ?? 0;
      if (index >= 0 && index < PulseRepeatMode.values.length) {
        return PulseRepeatMode.values[index];
      }
      return PulseRepeatMode.off;
    } catch (_) {
      return PulseRepeatMode.off;
    }
  }

  Future<void> saveRepeatMode(PulseRepeatMode mode) async {
    try {
      await _prefs.setInt(_repeatModeKey, mode.index);
    } catch (_) {}
  }

  bool loadShuffleEnabled() {
    try {
      return _prefs.getBool(_shuffleKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveShuffleEnabled(bool enabled) async {
    try {
      await _prefs.setBool(_shuffleKey, enabled);
    } catch (_) {}
  }

  bool loadIsDarkMode() {
    try {
      return _prefs.getBool(_isDarkModeKey) ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> saveIsDarkMode(bool isDark) async {
    try {
      await _prefs.setBool(_isDarkModeKey, isDark);
    } catch (_) {}
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/audio_player_service.dart';
import '../../../../shared/models/player_state.dart';
import '../../../../shared/models/track.dart';
import '../../../../shared/providers/core_providers.dart';
import '../../domain/playback_queue_manager.dart';

/// Coordinates [PlaybackQueueManager], [AudioPlayerService], and persisted preferences.
class PlayerNotifier extends Notifier<PulsePlayerState> {
  late PlaybackQueueManager _queueManager;
  late AudioPlayerService _audio;

  final List<StreamSubscription<dynamic>> _subscriptions = [];
  int _operationToken = 0;

  @override
  PulsePlayerState build() {
    _audio = ref.read(audioPlayerServiceProvider);
    final persistence = ref.read(persistenceServiceProvider);

    final savedShuffle = persistence.loadShuffleEnabled();
    final savedRepeat = persistence.loadRepeatMode();

    _queueManager = PlaybackQueueManager(
      shuffleEnabled: savedShuffle,
      repeatMode: savedRepeat,
    );

    _bindAudioStreams();
    ref.onDispose(_disposeSubscriptions);

    return PulsePlayerState(
      shuffleEnabled: savedShuffle,
      repeatMode: savedRepeat,
    );
  }

  void _bindAudioStreams() {
    _subscriptions.add(
      _audio.positionStream.listen((position) {
        if (state.hasTrack) {
          state = state.copyWith(position: position);
        }
      }),
    );

    _subscriptions.add(
      _audio.durationStream.listen((duration) {
        if (duration != null && duration > Duration.zero && state.hasTrack) {
          state = state.copyWith(duration: duration);
        }
      }),
    );

    _subscriptions.add(
      _audio.playingStream.listen((playing) {
        if (!state.hasTrack) return;
        if (state.status == PlaybackStatus.loading && !playing) return;
        if (state.status == PlaybackStatus.completed && !playing) return;
        if (state.status == PlaybackStatus.error && !playing) return;
        state = state.copyWith(
          status: playing ? PlaybackStatus.playing : PlaybackStatus.paused,
        );
      }),
    );

    _subscriptions.add(
      _audio.completionStream.listen((_) {
        _handleTrackCompletion();
      }),
    );

    _subscriptions.add(
      _audio.errorStream.listen((message) {
        state = state.copyWith(
          status: PlaybackStatus.error,
          errorMessage: message,
        );
      }),
    );
  }

  void _disposeSubscriptions() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  /// Plays [tracks] starting at [startIndex], replacing the current queue.
  Future<void> playFromList(List<Track> tracks, int startIndex) async {
    if (startIndex < 0 || startIndex >= tracks.length) return;
    if (!tracks[startIndex].hasPreview) return;

    final command = _queueManager.setQueueAndPlay(tracks, startIndex);
    await _executeCommand(command);
  }

  /// Jumps directly to [index] in the current queue.
  Future<void> jumpToQueueIndex(int index) async {
    final command = _queueManager.jumpToIndex(index);
    await _executeCommand(command);
  }

  /// Toggles play/pause for the active track.
  Future<void> togglePlayPause() async {
    final current = state.currentTrack;
    if (current == null || !current.hasPreview) return;

    if (state.status == PlaybackStatus.playing) {
      await _audio.pause();
      state = state.copyWith(status: PlaybackStatus.paused);
      return;
    }

    if (state.status == PlaybackStatus.completed ||
        state.status == PlaybackStatus.error) {
      await _executeCommand(PlaybackCommand.playTrack(current));
      return;
    }

    await _audio.resume();
    state = state.copyWith(status: PlaybackStatus.playing, clearError: true);
  }

  /// Skips to the next playable track.
  Future<void> next() async {
    final command = _queueManager.next(isAutoAdvance: false);
    await _executeCommand(command);
  }

  /// Restarts current track if > 3s elapsed, otherwise goes to previous track.
  Future<void> previous() async {
    final command = _queueManager.previous(state.position);
    await _executeCommand(command);
  }

  /// Seeks to [position] in the active preview.
  Future<void> seek(Duration position) async {
    final maxMs = state.duration.inMilliseconds;
    final clampedMs = position.inMilliseconds.clamp(
      0,
      maxMs > 0 ? maxMs : 30000,
    );
    final clamped = Duration(milliseconds: clampedMs);
    state = state.copyWith(position: clamped);
    await _audio.seek(clamped);
  }

  /// Toggles shuffle mode while preserving current track playback.
  Future<void> toggleShuffle() async {
    final nextValue = !_queueManager.shuffleEnabled;
    _queueManager.setShuffle(nextValue);
    _syncQueueSnapshot(shuffleEnabled: nextValue);
    await ref.read(persistenceServiceProvider).saveShuffleEnabled(nextValue);
  }

  /// Cycles repeat mode: off -> all -> one -> off.
  Future<void> cycleRepeatMode() async {
    final nextMode = _queueManager.repeatMode.next;
    _queueManager.setRepeatMode(nextMode);
    state = state.copyWith(repeatMode: nextMode);
    await ref.read(persistenceServiceProvider).saveRepeatMode(nextMode);
  }

  /// Removes track at [index] from queue; advances or stops if it was current.
  Future<void> removeFromQueue(int index) async {
    final command = _queueManager.removeAt(index);
    if (command != null) {
      await _executeCommand(command);
    } else {
      _syncQueueSnapshot();
    }
  }

  /// Reorders tracks inside the active queue.
  void reorderQueue(int oldIndex, int newIndex) {
    _queueManager.reorder(oldIndex, newIndex);
    _syncQueueSnapshot();
  }

  /// Clears all upcoming tracks after the current track.
  void clearUpcoming() {
    _queueManager.clearUpcoming();
    _syncQueueSnapshot();
  }

  Future<void> _handleTrackCompletion() async {
    final command = _queueManager.next(isAutoAdvance: true);
    await _executeCommand(command, isAutoAdvanceStop: true);
  }

  void _syncQueueSnapshot({bool? shuffleEnabled}) {
    state = state.copyWith(
      queue: _queueManager.queue,
      currentIndex: _queueManager.currentIndex,
      shuffleEnabled: shuffleEnabled ?? _queueManager.shuffleEnabled,
    );
  }

  Future<void> _executeCommand(
    PlaybackCommand command, {
    bool isAutoAdvanceStop = false,
  }) async {
    final token = ++_operationToken;

    switch (command.type) {
      case PlaybackCommandType.stop:
        await _audio.stop();
        if (token != _operationToken) return;
        state = state.copyWith(
          queue: _queueManager.queue,
          currentIndex: _queueManager.currentIndex,
          status: isAutoAdvanceStop && _queueManager.currentTrack != null
              ? PlaybackStatus.completed
              : PlaybackStatus.paused,
          position: Duration.zero,
          clearError: true,
        );
        return;

      case PlaybackCommandType.restartCurrent:
        final track = command.track;
        if (track == null || !track.hasPreview) return;
        _syncQueueSnapshot();
        state = state.copyWith(
          position: Duration.zero,
          status: PlaybackStatus.playing,
          clearError: true,
        );
        await _audio.seek(Duration.zero);
        if (token != _operationToken) return;
        await _audio.resume();
        return;

      case PlaybackCommandType.playTrack:
        final track = command.track;
        if (track == null || !track.hasPreview) return;
        state = state.copyWith(
          queue: _queueManager.queue,
          currentIndex: _queueManager.currentIndex,
          status: PlaybackStatus.loading,
          position: Duration.zero,
          duration: track.duration,
          clearError: true,
        );

        try {
          await _audio.playUrl(track.previewUrl!);
          if (token != _operationToken) return;
          state = state.copyWith(
            status: PlaybackStatus.playing,
            clearError: true,
          );
        } catch (e) {
          if (token != _operationToken) return;
          state = state.copyWith(
            status: PlaybackStatus.error,
            errorMessage:
                'Could not play "${track.title}". Check connection and retry.',
          );
        }
        return;
    }
  }
}

final playerProvider = NotifierProvider<PlayerNotifier, PulsePlayerState>(
  PlayerNotifier.new,
);

/// Selective providers to minimize widget rebuilds across track lists.
final currentTrackProvider = Provider<Track?>((ref) {
  return ref.watch(playerProvider.select((s) => s.currentTrack));
});

final isTrackActiveProvider = Provider.family<bool, int>((ref, trackId) {
  return ref.watch(playerProvider.select((s) => s.currentTrack?.id == trackId));
});

final isTrackCurrentlyPlayingProvider = Provider.family<bool, int>((
  ref,
  trackId,
) {
  return ref.watch(
    playerProvider.select((s) => s.currentTrack?.id == trackId && s.isPlaying),
  );
});

/// Extracts an adaptive ambient accent color for the current track's artwork.
class PlayerAmbientColorNotifier extends Notifier<Color?> {
  int _colorToken = 0;

  @override
  Color? build() {
    final track = ref.watch(currentTrackProvider);
    final url = track?.artworkForSize(300);
    _updateColor(url);
    return null;
  }

  Future<void> _updateColor(String? url) async {
    final token = ++_colorToken;
    if (url == null) {
      state = null;
      return;
    }
    final service = ref.read(artworkColorServiceProvider);
    final color = await service.extractAccentColor(url);
    if (token == _colorToken) {
      state = color;
    }
  }
}

final playerAmbientColorProvider =
    NotifierProvider<PlayerAmbientColorNotifier, Color?>(
      PlayerAmbientColorNotifier.new,
    );

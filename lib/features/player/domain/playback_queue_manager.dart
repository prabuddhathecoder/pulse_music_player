import 'dart:math';

import '../../../shared/models/repeat_mode.dart';
import '../../../shared/models/track.dart';

/// Action emitted by [PlaybackQueueManager] for the audio controller to execute.
enum PlaybackCommandType { playTrack, restartCurrent, stop }

/// Command describing the next audio operation after a queue mutation.
class PlaybackCommand {
  const PlaybackCommand._({required this.type, this.track});

  const PlaybackCommand.playTrack(Track track)
    : this._(type: PlaybackCommandType.playTrack, track: track);

  const PlaybackCommand.restartCurrent(Track track)
    : this._(type: PlaybackCommandType.restartCurrent, track: track);

  const PlaybackCommand.stop() : this._(type: PlaybackCommandType.stop);

  final PlaybackCommandType type;
  final Track? track;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlaybackCommand &&
        other.type == type &&
        other.track == track;
  }

  @override
  int get hashCode => Object.hash(type, track);
}

/// Pure Dart queue & playback rule engine (independent of Flutter/audio plugins).
class PlaybackQueueManager {
  PlaybackQueueManager({
    Random? random,
    // ignore: prefer_initializing_formals
    bool shuffleEnabled = false,
    // ignore: prefer_initializing_formals
    PulseRepeatMode repeatMode = PulseRepeatMode.off,
  }) : _random = random ?? Random(),
       _shuffleEnabled = shuffleEnabled,
       _repeatMode = repeatMode;

  final Random _random;

  List<Track> _originalQueue = [];
  List<Track> _activeQueue = [];
  int _currentIndex = -1;
  bool _shuffleEnabled;
  PulseRepeatMode _repeatMode;

  List<Track> get queue => List.unmodifiable(_activeQueue);
  List<Track> get originalQueue => List.unmodifiable(_originalQueue);
  int get currentIndex => _currentIndex;
  bool get shuffleEnabled => _shuffleEnabled;
  PulseRepeatMode get repeatMode => _repeatMode;

  Track? get currentTrack {
    if (_currentIndex < 0 || _currentIndex >= _activeQueue.length) {
      return null;
    }
    return _activeQueue[_currentIndex];
  }

  void setRepeatMode(PulseRepeatMode mode) {
    _repeatMode = mode;
  }

  /// Replaces the queue with [tracks] and starts playback at [startIndex].
  PlaybackCommand setQueueAndPlay(List<Track> tracks, int startIndex) {
    if (tracks.isEmpty || startIndex < 0 || startIndex >= tracks.length) {
      _originalQueue = [];
      _activeQueue = [];
      _currentIndex = -1;
      return const PlaybackCommand.stop();
    }

    final selected = tracks[startIndex];
    if (!selected.hasPreview) {
      return const PlaybackCommand.stop();
    }

    _originalQueue = List<Track>.of(tracks);
    if (_shuffleEnabled) {
      _activeQueue = _buildShuffledQueue(_originalQueue, startIndex);
      _currentIndex = 0;
    } else {
      _activeQueue = List<Track>.of(_originalQueue);
      _currentIndex = startIndex;
    }

    return PlaybackCommand.playTrack(selected);
  }

  /// Plays a specific index inside the existing queue (e.g. from the Queue tab).
  PlaybackCommand jumpToIndex(int index) {
    if (index < 0 || index >= _activeQueue.length) {
      return const PlaybackCommand.stop();
    }
    final target = _activeQueue[index];
    if (!target.hasPreview) {
      return const PlaybackCommand.stop();
    }
    _currentIndex = index;
    return PlaybackCommand.playTrack(target);
  }

  /// Advances to the next eligible track, respecting repeat modes & unplayable tracks.
  PlaybackCommand next({bool isAutoAdvance = false}) {
    if (_activeQueue.isEmpty || _currentIndex < 0) {
      return const PlaybackCommand.stop();
    }

    final current = currentTrack;
    if (isAutoAdvance && _repeatMode == PulseRepeatMode.one) {
      if (current != null && current.hasPreview) {
        return PlaybackCommand.restartCurrent(current);
      }
    }

    final nextPlayable = _findNextPlayableIndex(_currentIndex + 1);
    if (nextPlayable != null) {
      _currentIndex = nextPlayable;
      return PlaybackCommand.playTrack(_activeQueue[_currentIndex]);
    }

    if (_repeatMode == PulseRepeatMode.all) {
      final wrappedIndex = _findNextPlayableIndex(0, maxIndex: _currentIndex);
      if (wrappedIndex != null) {
        _currentIndex = wrappedIndex;
        return PlaybackCommand.playTrack(_activeQueue[_currentIndex]);
      }
    }

    return const PlaybackCommand.stop();
  }

  /// Restarts current track if elapsed > 3s, otherwise moves to previous playable track.
  PlaybackCommand previous(Duration currentPosition) {
    if (_activeQueue.isEmpty || _currentIndex < 0) {
      return const PlaybackCommand.stop();
    }

    final current = currentTrack;
    if (currentPosition > const Duration(seconds: 3)) {
      if (current != null && current.hasPreview) {
        return PlaybackCommand.restartCurrent(current);
      }
    }

    final prevPlayable = _findPreviousPlayableIndex(_currentIndex - 1);
    if (prevPlayable != null) {
      _currentIndex = prevPlayable;
      return PlaybackCommand.playTrack(_activeQueue[_currentIndex]);
    }

    if (_repeatMode == PulseRepeatMode.all) {
      final wrappedPrev = _findPreviousPlayableIndex(
        _activeQueue.length - 1,
        minIndex: _currentIndex,
      );
      if (wrappedPrev != null) {
        _currentIndex = wrappedPrev;
        return PlaybackCommand.playTrack(_activeQueue[_currentIndex]);
      }
    }

    if (current != null && current.hasPreview) {
      return PlaybackCommand.restartCurrent(current);
    }
    return const PlaybackCommand.stop();
  }

  /// Enables or disables shuffle while keeping the current track playing.
  void setShuffle(bool enabled) {
    if (_shuffleEnabled == enabled) return;
    _shuffleEnabled = enabled;

    final current = currentTrack;
    if (_activeQueue.isEmpty || current == null) return;

    if (enabled) {
      final originalIdx = _originalQueue.indexOf(current);
      if (originalIdx >= 0) {
        _activeQueue = _buildShuffledQueue(_originalQueue, originalIdx);
      } else {
        final remaining = List<Track>.of(_activeQueue)..removeAt(_currentIndex);
        remaining.shuffle(_random);
        _activeQueue = [current, ...remaining];
      }
      _currentIndex = 0;
    } else {
      _activeQueue = List<Track>.of(_originalQueue);
      final restoredIndex = _activeQueue.indexOf(current);
      _currentIndex = restoredIndex >= 0 ? restoredIndex : 0;
    }
  }

  /// Removes track at [index]. Returns a [PlaybackCommand] only if the current track changed/stopped.
  PlaybackCommand? removeAt(int index) {
    if (index < 0 || index >= _activeQueue.length) return null;

    final wasCurrent = index == _currentIndex;
    final removed = _activeQueue.removeAt(index);
    _originalQueue.remove(removed);

    if (_activeQueue.isEmpty) {
      _currentIndex = -1;
      return wasCurrent ? const PlaybackCommand.stop() : null;
    }

    if (index < _currentIndex) {
      _currentIndex--;
      return null;
    }

    if (!wasCurrent) {
      return null;
    }

    // Current track was removed: move to next playable track or stop if none.
    final nextPlayable = _findNextPlayableIndex(_currentIndex);
    if (nextPlayable != null) {
      _currentIndex = nextPlayable;
      return PlaybackCommand.playTrack(_activeQueue[_currentIndex]);
    }

    _currentIndex = -1;
    return const PlaybackCommand.stop();
  }

  /// Reorders a track from [oldIndex] to final [newIndex] (0-based within queue bounds).
  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= _activeQueue.length ||
        newIndex < 0 ||
        newIndex >= _activeQueue.length ||
        oldIndex == newIndex) {
      return;
    }

    final item = _activeQueue.removeAt(oldIndex);
    _activeQueue.insert(newIndex, item);

    if (oldIndex == _currentIndex) {
      _currentIndex = newIndex;
    } else if (oldIndex < _currentIndex && newIndex >= _currentIndex) {
      _currentIndex--;
    } else if (oldIndex > _currentIndex && newIndex <= _currentIndex) {
      _currentIndex++;
    }

    if (!_shuffleEnabled) {
      _originalQueue = List<Track>.of(_activeQueue);
    }
  }

  /// Removes all tracks after the currently playing track.
  void clearUpcoming() {
    if (_currentIndex < 0 || _currentIndex >= _activeQueue.length - 1) return;
    final removed = _activeQueue.sublist(_currentIndex + 1);
    _activeQueue = _activeQueue.sublist(0, _currentIndex + 1);
    for (final track in removed) {
      _originalQueue.remove(track);
    }
  }

  List<Track> _buildShuffledQueue(List<Track> source, int anchorIndex) {
    final anchor = source[anchorIndex];
    final remaining = <Track>[];
    for (var i = 0; i < source.length; i++) {
      if (i != anchorIndex) {
        remaining.add(source[i]);
      }
    }
    remaining.shuffle(_random);
    return [anchor, ...remaining];
  }

  int? _findNextPlayableIndex(int startIndex, {int? maxIndex}) {
    final limit = maxIndex ?? (_activeQueue.length - 1);
    for (var i = startIndex; i <= limit && i < _activeQueue.length; i++) {
      if (_activeQueue[i].hasPreview) {
        return i;
      }
    }
    return null;
  }

  int? _findPreviousPlayableIndex(int startIndex, {int minIndex = 0}) {
    for (var i = startIndex; i >= minIndex && i >= 0; i--) {
      if (_activeQueue[i].hasPreview) {
        return i;
      }
    }
    return null;
  }
}

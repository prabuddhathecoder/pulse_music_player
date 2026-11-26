import 'repeat_mode.dart';
import 'track.dart';

/// Playback lifecycle status for the audio player UI.
enum PlaybackStatus { idle, loading, playing, paused, completed, error }

/// Immutable snapshot of the global audio player & queue state.
class PulsePlayerState {
  const PulsePlayerState({
    this.queue = const [],
    this.currentIndex = -1,
    this.status = PlaybackStatus.idle,
    this.position = Duration.zero,
    this.duration = const Duration(seconds: 30),
    this.shuffleEnabled = false,
    this.repeatMode = PulseRepeatMode.off,
    this.errorMessage,
  });

  final List<Track> queue;
  final int currentIndex;
  final PlaybackStatus status;
  final Duration position;
  final Duration duration;
  final bool shuffleEnabled;
  final PulseRepeatMode repeatMode;
  final String? errorMessage;

  Track? get currentTrack {
    if (currentIndex < 0 || currentIndex >= queue.length) return null;
    return queue[currentIndex];
  }

  bool get hasTrack => currentTrack != null;
  bool get isPlaying => status == PlaybackStatus.playing;
  bool get isLoading => status == PlaybackStatus.loading;

  double get progress {
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 0;
    return (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  List<Track> get upcomingTracks {
    if (currentIndex < 0 || currentIndex >= queue.length - 1) return const [];
    return queue.sublist(currentIndex + 1);
  }

  PulsePlayerState copyWith({
    List<Track>? queue,
    int? currentIndex,
    PlaybackStatus? status,
    Duration? position,
    Duration? duration,
    bool? shuffleEnabled,
    PulseRepeatMode? repeatMode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PulsePlayerState(
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      status: status ?? this.status,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      repeatMode: repeatMode ?? this.repeatMode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

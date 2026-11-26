import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Platform-agnostic audio player contract so playback logic can be tested cleanly.
abstract class AudioPlayerService {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<bool> get playingStream;
  Stream<void> get completionStream;
  Stream<String> get errorStream;

  Future<void> init();
  Future<void> playUrl(String url);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> dispose();
}

/// Real audio playback implementation backed by `just_audio` and `audio_session`.
class JustAudioPlayerService implements AudioPlayerService {
  JustAudioPlayerService({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  final StreamController<void> _completionController =
      StreamController<void>.broadcast();
  final StreamController<String> _errorController =
      StreamController<String>.broadcast();

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _becomingNoisySub;
  bool _initialized = false;
  bool _disposed = false;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<bool> get playingStream => _player.playingStream;

  @override
  Stream<void> get completionStream => _completionController.stream;

  @override
  Stream<String> get errorStream => _errorController.stream;

  @override
  Future<void> init() async {
    if (_initialized || _disposed) return;
    _initialized = true;

    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _interruptionSub = session.interruptionEventStream.listen((event) {
        if (event.begin && _player.playing) {
          _player.pause();
        }
      });
      _becomingNoisySub = session.becomingNoisyEventStream.listen((_) {
        if (_player.playing) {
          _player.pause();
        }
      });
    } catch (_) {
      // AudioSession may be partially unsupported on some desktop targets; playback still works.
    }

    _playerStateSub = _player.playerStateStream.listen(
      (state) {
        if (state.processingState == ProcessingState.completed) {
          if (!_completionController.isClosed) {
            _completionController.add(null);
          }
        }
      },
      onError: (Object error, StackTrace _) {
        if (!_errorController.isClosed) {
          _errorController.add(
            'Audio playback error. Please try another track.',
          );
        }
      },
    );
  }

  @override
  Future<void> playUrl(String url) async {
    if (_disposed) return;
    await init();
    try {
      await _player.stop();
      await _player.setUrl(url);
      await _player.play();
    } on PlayerException catch (e) {
      throw Exception(e.message ?? 'Unable to play this preview.');
    } on PlayerInterruptedException {
      // Expected when superseded by a rapid track switch; safe to ignore.
    }
  }

  @override
  Future<void> pause() async {
    if (_disposed) return;
    await _player.pause();
  }

  @override
  Future<void> resume() async {
    if (_disposed) return;
    await _player.play();
  }

  @override
  Future<void> stop() async {
    if (_disposed) return;
    try {
      await _player.stop();
      await _player.seek(Duration.zero);
    } catch (_) {}
  }

  @override
  Future<void> seek(Duration position) async {
    if (_disposed) return;
    await _player.seek(position);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _playerStateSub?.cancel();
    await _interruptionSub?.cancel();
    await _becomingNoisySub?.cancel();
    await _completionController.close();
    await _errorController.close();
    await _player.dispose();
  }
}

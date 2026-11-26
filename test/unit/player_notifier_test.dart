import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulse_music_player/core/services/audio_player_service.dart';
import 'package:pulse_music_player/features/player/presentation/providers/player_provider.dart';
import 'package:pulse_music_player/shared/models/player_state.dart';
import 'package:pulse_music_player/shared/models/repeat_mode.dart';
import 'package:pulse_music_player/shared/models/track.dart';
import 'package:pulse_music_player/shared/providers/core_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAudioPlayerService implements AudioPlayerService {
  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration?>.broadcast();
  final _playingController = StreamController<bool>.broadcast();
  final _completionController = StreamController<void>.broadcast();
  final _errorController = StreamController<String>.broadcast();

  final List<String> playedUrls = [];
  Duration? lastSeek;
  bool paused = false;
  bool stopped = false;
  Duration artificialLoadDelay = Duration.zero;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration?> get durationStream => _durationController.stream;

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Stream<void> get completionStream => _completionController.stream;

  @override
  Stream<String> get errorStream => _errorController.stream;

  @override
  Future<void> init() async {}

  @override
  Future<void> playUrl(String url) async {
    if (artificialLoadDelay > Duration.zero) {
      await Future<void>.delayed(artificialLoadDelay);
    }
    playedUrls.add(url);
    stopped = false;
    paused = false;
    _playingController.add(true);
  }

  @override
  Future<void> pause() async {
    paused = true;
    _playingController.add(false);
  }

  @override
  Future<void> resume() async {
    paused = false;
    _playingController.add(true);
  }

  @override
  Future<void> stop() async {
    stopped = true;
    _playingController.add(false);
  }

  @override
  Future<void> seek(Duration position) async {
    lastSeek = position;
    _positionController.add(position);
  }

  void emitCompletion() => _completionController.add(null);

  @override
  Future<void> dispose() async {
    await _positionController.close();
    await _durationController.close();
    await _playingController.close();
    await _completionController.close();
    await _errorController.close();
  }
}

Track _track(int id) => Track(
  id: id,
  title: 'Track $id',
  artist: 'Artist $id',
  album: 'Album $id',
  previewUrl: 'https://audio.example.com/$id.m4a',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioPlayerService fakeAudio;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    fakeAudio = FakeAudioPlayerService();

    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        audioPlayerServiceProvider.overrideWithValue(fakeAudio),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test(
    'Rapid track selection prevents stale track from overwriting UI state',
    () async {
      fakeAudio.artificialLoadDelay = const Duration(milliseconds: 30);
      final notifier = container.read(playerProvider.notifier);
      final tracks = [_track(1), _track(2), _track(3)];

      // Fire two selections back-to-back before the first finishes loading
      final first = notifier.playFromList(tracks, 0);
      final second = notifier.playFromList(tracks, 2);

      await Future.wait([first, second]);

      final state = container.read(playerProvider);
      expect(state.currentTrack, tracks[2]);
      expect(state.status, PlaybackStatus.playing);
    },
  );

  test('Auto-advance respects Repeat Off and stops at end of queue', () async {
    final notifier = container.read(playerProvider.notifier);
    final tracks = [_track(1), _track(2)];

    await notifier.playFromList(tracks, 1);
    fakeAudio.emitCompletion();
    await Future<void>.delayed(const Duration(milliseconds: 10));

    final state = container.read(playerProvider);
    expect(state.isPlaying, isFalse);
    expect(state.status, PlaybackStatus.completed);
    expect(fakeAudio.stopped, isTrue);
  });

  test('cycleRepeatMode and toggleShuffle update state cleanly', () async {
    final notifier = container.read(playerProvider.notifier);

    await notifier.cycleRepeatMode();
    expect(container.read(playerProvider).repeatMode, PulseRepeatMode.all);

    await notifier.cycleRepeatMode();
    expect(container.read(playerProvider).repeatMode, PulseRepeatMode.one);

    await notifier.toggleShuffle();
    expect(container.read(playerProvider).shuffleEnabled, isTrue);
  });
}

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pulse_music_player/features/player/domain/playback_queue_manager.dart';
import 'package:pulse_music_player/shared/models/repeat_mode.dart';
import 'package:pulse_music_player/shared/models/track.dart';

Track _track(int id, {bool hasPreview = true}) {
  return Track(
    id: id,
    title: 'Track $id',
    artist: 'Artist $id',
    album: 'Album $id',
    previewUrl: hasPreview ? 'https://audio.example.com/$id.m4a' : null,
  );
}

void main() {
  group('PlaybackQueueManager', () {
    test('Rule 1: setQueueAndPlay sets queue and starts at selected index', () {
      final manager = PlaybackQueueManager();
      final tracks = [_track(1), _track(2), _track(3)];

      final cmd = manager.setQueueAndPlay(tracks, 1);

      expect(cmd, PlaybackCommand.playTrack(tracks[1]));
      expect(manager.queue, tracks);
      expect(manager.currentIndex, 1);
      expect(manager.currentTrack, tracks[1]);
    });

    test(
      'Rule 2: previous restarts current track when position > 3 seconds',
      () {
        final manager = PlaybackQueueManager();
        final tracks = [_track(1), _track(2), _track(3)];
        manager.setQueueAndPlay(tracks, 1);

        final cmd = manager.previous(const Duration(seconds: 4));

        expect(cmd, PlaybackCommand.restartCurrent(tracks[1]));
        expect(manager.currentIndex, 1);
      },
    );

    test(
      'Rule 2: previous goes to preceding track when position <= 3 seconds',
      () {
        final manager = PlaybackQueueManager();
        final tracks = [_track(1), _track(2), _track(3)];
        manager.setQueueAndPlay(tracks, 1);

        final cmd = manager.previous(const Duration(seconds: 3));

        expect(cmd, PlaybackCommand.playTrack(tracks[0]));
        expect(manager.currentIndex, 0);
      },
    );

    test(
      'Rule 2: previous at first index with repeat off restarts current',
      () {
        final manager = PlaybackQueueManager();
        final tracks = [_track(1), _track(2)];
        manager.setQueueAndPlay(tracks, 0);

        final cmd = manager.previous(const Duration(seconds: 1));

        expect(cmd, PlaybackCommand.restartCurrent(tracks[0]));
        expect(manager.currentIndex, 0);
      },
    );

    test(
      'Rule 3: Repeat Off stops at final track on auto-advance and manual next',
      () {
        final manager = PlaybackQueueManager(repeatMode: PulseRepeatMode.off);
        final tracks = [_track(1), _track(2)];
        manager.setQueueAndPlay(tracks, 1);

        final autoCmd = manager.next(isAutoAdvance: true);
        expect(autoCmd, const PlaybackCommand.stop());

        final manualCmd = manager.next(isAutoAdvance: false);
        expect(manualCmd, const PlaybackCommand.stop());
      },
    );

    test(
      'Rule 3: Repeat All wraps to first playable track at end of queue',
      () {
        final manager = PlaybackQueueManager(repeatMode: PulseRepeatMode.all);
        final tracks = [_track(1), _track(2), _track(3)];
        manager.setQueueAndPlay(tracks, 2);

        final cmd = manager.next(isAutoAdvance: true);

        expect(cmd, PlaybackCommand.playTrack(tracks[0]));
        expect(manager.currentIndex, 0);
      },
    );

    test('Rule 3: Repeat One replays current track on auto-advance', () {
      final manager = PlaybackQueueManager(repeatMode: PulseRepeatMode.one);
      final tracks = [_track(1), _track(2)];
      manager.setQueueAndPlay(tracks, 0);

      final cmd = manager.next(isAutoAdvance: true);

      expect(cmd, PlaybackCommand.restartCurrent(tracks[0]));
      expect(manager.currentIndex, 0);
    });

    test(
      'Rule 3: Manual next still advances to next song when Repeat One is active',
      () {
        final manager = PlaybackQueueManager(repeatMode: PulseRepeatMode.one);
        final tracks = [_track(1), _track(2), _track(3)];
        manager.setQueueAndPlay(tracks, 0);

        final cmd = manager.next(isAutoAdvance: false);

        expect(cmd, PlaybackCommand.playTrack(tracks[1]));
        expect(manager.currentIndex, 1);
      },
    );

    test(
      'Rule 4: Shuffle ON keeps current playing and plays all without repeats',
      () {
        final manager = PlaybackQueueManager(random: Random(42));
        final tracks = List.generate(6, (i) => _track(i + 1));
        manager.setQueueAndPlay(tracks, 2); // Track 3 is current

        manager.setShuffle(true);

        expect(manager.shuffleEnabled, isTrue);
        expect(manager.currentTrack, tracks[2]);
        expect(manager.currentIndex, 0);
        expect(manager.queue.length, tracks.length);
        expect(manager.queue.toSet(), tracks.toSet());

        // Advance through all remaining songs and verify no repeats
        final playedIds = <int>[manager.currentTrack!.id];
        for (var i = 0; i < tracks.length - 1; i++) {
          final cmd = manager.next(isAutoAdvance: true);
          expect(cmd.type, PlaybackCommandType.playTrack);
          playedIds.add(cmd.track!.id);
        }

        expect(playedIds.length, tracks.length);
        expect(playedIds.toSet().length, tracks.length);
      },
    );

    test(
      'Rule 4: Shuffle OFF restores original order continuing from current track',
      () {
        final manager = PlaybackQueueManager(random: Random(7));
        final tracks = [_track(1), _track(2), _track(3), _track(4)];
        manager.setQueueAndPlay(tracks, 1);
        manager.setShuffle(true);

        // Move to another shuffled track
        final nextCmd = manager.next();
        final activeAfterNext = nextCmd.track!;

        manager.setShuffle(false);

        expect(manager.shuffleEnabled, isFalse);
        expect(manager.queue, tracks);
        expect(manager.currentTrack, activeAfterNext);
        expect(manager.currentIndex, tracks.indexOf(activeAfterNext));
      },
    );

    test('Rule 5: Removing current track selects the next playable song', () {
      final manager = PlaybackQueueManager();
      final tracks = [_track(1), _track(2), _track(3)];
      manager.setQueueAndPlay(tracks, 1); // Track 2 playing

      final cmd = manager.removeAt(1);

      expect(cmd, PlaybackCommand.playTrack(tracks[2]));
      expect(manager.queue, [tracks[0], tracks[2]]);
      expect(manager.currentIndex, 1);
      expect(manager.currentTrack, tracks[2]);
    });

    test('Rule 5: Removing non-current track keeps current song playing', () {
      final manager = PlaybackQueueManager();
      final tracks = [_track(1), _track(2), _track(3)];
      manager.setQueueAndPlay(tracks, 2); // Track 3 playing

      final cmd = manager.removeAt(0); // Remove Track 1 before current

      expect(cmd, isNull);
      expect(manager.currentIndex, 1);
      expect(manager.currentTrack, tracks[2]);
    });

    test('Rule 5: Removing the last current track stops playback', () {
      final manager = PlaybackQueueManager();
      final tracks = [_track(1), _track(2)];
      manager.setQueueAndPlay(tracks, 1); // Last track playing

      final cmd = manager.removeAt(1);

      expect(cmd, const PlaybackCommand.stop());
      expect(manager.currentIndex, -1);
      expect(manager.currentTrack, isNull);
    });

    test(
      'Rule 6: Songs with missing preview URLs are skipped by next, auto-advance, and previous',
      () {
        final manager = PlaybackQueueManager();
        final tracks = [
          _track(1, hasPreview: true),
          _track(2, hasPreview: false),
          _track(3, hasPreview: false),
          _track(4, hasPreview: true),
        ];
        manager.setQueueAndPlay(tracks, 0);

        // Next skips tracks 2 & 3
        final nextCmd = manager.next(isAutoAdvance: false);
        expect(nextCmd, PlaybackCommand.playTrack(tracks[3]));
        expect(manager.currentIndex, 3);

        // Previous skips tracks 3 & 2 back to 1
        final prevCmd = manager.previous(const Duration(seconds: 1));
        expect(prevCmd, PlaybackCommand.playTrack(tracks[0]));
        expect(manager.currentIndex, 0);

        // Auto-advance also skips tracks 2 & 3
        final autoCmd = manager.next(isAutoAdvance: true);
        expect(autoCmd, PlaybackCommand.playTrack(tracks[3]));
      },
    );

    test(
      'Rule 6: Tapping track without preview URL does not start playback',
      () {
        final manager = PlaybackQueueManager();
        final tracks = [
          _track(1, hasPreview: false),
          _track(2, hasPreview: true),
        ];

        final cmd = manager.setQueueAndPlay(tracks, 0);

        expect(cmd, const PlaybackCommand.stop());
        expect(manager.currentTrack, isNull);
      },
    );

    test('Empty queue handling returns stop safely', () {
      final manager = PlaybackQueueManager();

      expect(
        manager.setQueueAndPlay(const [], 0),
        const PlaybackCommand.stop(),
      );
      expect(manager.next(), const PlaybackCommand.stop());
      expect(manager.previous(Duration.zero), const PlaybackCommand.stop());
      expect(manager.removeAt(0), isNull);
    });

    test('Single-track queue handling across repeat modes', () {
      final single = [_track(1)];
      final manager = PlaybackQueueManager(repeatMode: PulseRepeatMode.off);
      manager.setQueueAndPlay(single, 0);

      expect(manager.next(isAutoAdvance: true), const PlaybackCommand.stop());

      manager.setRepeatMode(PulseRepeatMode.all);
      expect(
        manager.next(isAutoAdvance: true),
        PlaybackCommand.playTrack(single[0]),
      );

      manager.setRepeatMode(PulseRepeatMode.one);
      expect(
        manager.next(isAutoAdvance: true),
        PlaybackCommand.restartCurrent(single[0]),
      );
    });

    test('Queue reordering keeps currentTrack pointer accurate', () {
      final manager = PlaybackQueueManager();
      final tracks = [_track(1), _track(2), _track(3), _track(4)];
      manager.setQueueAndPlay(tracks, 1); // Track 2 at index 1

      // Move Track 4 (index 3) before Track 2 (index 0)
      manager.reorder(3, 0);
      expect(manager.currentTrack, tracks[1]);
      expect(manager.currentIndex, 2);

      // Move Track 2 (now index 2) to index 3
      manager.reorder(2, 3);
      expect(manager.currentTrack, tracks[1]);
      expect(manager.currentIndex, 3);
    });

    test('clearUpcoming removes only tracks after currentIndex', () {
      final manager = PlaybackQueueManager();
      final tracks = [_track(1), _track(2), _track(3), _track(4)];
      manager.setQueueAndPlay(tracks, 1);

      manager.clearUpcoming();

      expect(manager.queue, [tracks[0], tracks[1]]);
      expect(manager.currentTrack, tracks[1]);
    });

    test('Rapid queue replacements remain consistent', () {
      final manager = PlaybackQueueManager();
      final listA = [_track(1), _track(2)];
      final listB = [_track(10), _track(11), _track(12)];

      manager.setQueueAndPlay(listA, 0);
      manager.next();
      final finalCmd = manager.setQueueAndPlay(listB, 2);

      expect(finalCmd, PlaybackCommand.playTrack(listB[2]));
      expect(manager.queue, listB);
      expect(manager.currentIndex, 2);
      expect(manager.currentTrack, listB[2]);
    });
  });
}

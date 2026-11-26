import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulse_music_player/app/theme/app_theme.dart';
import 'package:pulse_music_player/core/widgets/mini_player.dart';
import 'package:pulse_music_player/core/widgets/track_list_tile.dart';
import 'package:pulse_music_player/features/library/presentation/screens/library_screen.dart';
import 'package:pulse_music_player/features/player/presentation/providers/player_provider.dart';
import 'package:pulse_music_player/features/player/presentation/screens/now_playing_screen.dart';
import 'package:pulse_music_player/shared/models/track.dart';
import 'package:pulse_music_player/shared/providers/core_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../unit/player_notifier_test.dart';

Widget _wrapWithApp({
  required Widget child,
  required SharedPreferences prefs,
  required FakeAudioPlayerService fakeAudio,
  Size screenSize = const Size(390, 844),
  double textScale = 1.0,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      audioPlayerServiceProvider.overrideWithValue(fakeAudio),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, _) {
        return MaterialApp(
          theme: AppTheme.dark(),
          builder: (context, widget) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: screenSize,
                textScaler: TextScaler.linear(textScale),
              ),
              child: widget!,
            );
          },
          home: Scaffold(body: child),
        );
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late FakeAudioPlayerService fakeAudio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    fakeAudio = FakeAudioPlayerService();
  });

  testWidgets(
    'TrackListTile shows Preview unavailable and blocks tap when no preview',
    (tester) async {
      var tapped = false;
      const track = Track(
        id: 1,
        title: 'Very Long Song Title That Should Ellipsize Cleanly',
        artist: 'Artist Name',
        album: 'Album',
        previewUrl: null,
      );

      await tester.pumpWidget(
        _wrapWithApp(
          prefs: prefs,
          fakeAudio: fakeAudio,
          screenSize: const Size(320, 640),
          textScale: 1.3,
          child: TrackListTile(track: track, onTap: () => tapped = true),
        ),
      );
      await tester.pump();

      expect(find.text('Preview unavailable'), findsOneWidget);
      await tester.tap(find.byType(TrackListTile));
      expect(tapped, isFalse);
    },
  );

  testWidgets(
    'NowPlayingScreen displays required iTunes attribution on 320dp screen at 1.3x scale',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const track = Track(
        id: 10,
        title: 'Midnight Echoes in the Studio',
        artist: 'The Pulse Collective',
        album: 'Nocturnal',
        previewUrl: 'https://audio.example.com/10.m4a',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            audioPlayerServiceProvider.overrideWithValue(fakeAudio),
          ],
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (context, _) {
              return MaterialApp(
                theme: AppTheme.dark(),
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: const TextScaler.linear(1.3)),
                    child: child!,
                  );
                },
                home: Consumer(
                  builder: (context, ref, _) {
                    return ElevatedButton(
                      onPressed: () {
                        ref.read(playerProvider.notifier).playFromList([
                          track,
                        ], 0);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const NowPlayingScreen(),
                          ),
                        );
                      },
                      child: const Text('Open'),
                    );
                  },
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Previews provided courtesy of iTunes'), findsOneWidget);
      expect(find.text('Midnight Echoes in the Studio'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('0:30'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'LibraryScreen displays empty Favorites and switches to Play Queue tab',
    (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          prefs: prefs,
          fakeAudio: fakeAudio,
          child: const LibraryScreen(),
        ),
      );
      await tester.pump();

      expect(find.text('No Favorites Yet'), findsOneWidget);

      await tester.tap(find.text('Play Queue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Queue is Empty'), findsOneWidget);
    },
  );

  testWidgets('MiniPlayer is hidden when no track is loaded', (tester) async {
    await tester.pumpWidget(
      _wrapWithApp(
        prefs: prefs,
        fakeAudio: fakeAudio,
        child: const MiniPlayer(),
      ),
    );
    await tester.pump();

    expect(find.byType(Card), findsNothing);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
  });
}

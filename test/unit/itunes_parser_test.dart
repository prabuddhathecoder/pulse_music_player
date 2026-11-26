import 'package:flutter_test/flutter_test.dart';
import 'package:pulse_music_player/core/network/api_exceptions.dart';
import 'package:pulse_music_player/core/network/itunes_response_parser.dart';
import 'package:pulse_music_player/core/utils/artwork_url_helper.dart';
import 'package:pulse_music_player/core/utils/duration_formatter.dart';

void main() {
  group('ItunesResponseParser', () {
    test('parses raw JSON string response (text/javascript body)', () {
      const payload = '''
      {
        "resultCount": 2,
        "results": [
          {
            "trackId": 101,
            "trackName": "Yellow",
            "artistName": "Coldplay",
            "collectionName": "Parachutes",
            "artworkUrl100": "https://is1-ssl.mzstatic.com/image/thumb/100x100bb.jpg",
            "previewUrl": "https://audio-ssl.itunes.apple.com/preview.m4a"
          },
          {
            "trackId": 102,
            "trackName": "No Preview Track",
            "artistName": "Artist",
            "previewUrl": ""
          }
        ]
      }
      ''';

      final tracks = ItunesResponseParser.parseTracks(payload);

      expect(tracks.length, 2);
      expect(tracks[0].id, 101);
      expect(tracks[0].title, 'Yellow');
      expect(tracks[0].hasPreview, isTrue);
      expect(
        tracks[0].artworkForSize(600),
        'https://is1-ssl.mzstatic.com/image/thumb/600x600bb.jpg',
      );
      expect(tracks[1].hasPreview, isFalse);
      expect(tracks[1].album, 'Single');
    });

    test('deduplicates tracks with identical trackId', () {
      const payload = '''
      {
        "results": [
          {"trackId": 55, "trackName": "Song A", "artistName": "Artist"},
          {"trackId": 55, "trackName": "Song A Duplicate", "artistName": "Artist"}
        ]
      }
      ''';

      final tracks = ItunesResponseParser.parseTracks(payload);
      expect(tracks.length, 1);
    });

    test('throws ParsingException on malformed JSON', () {
      expect(
        () => ItunesResponseParser.parseTracks('{broken json'),
        throwsA(isA<ParsingException>()),
      );
    });

    test('returns empty list on null or empty string', () {
      expect(ItunesResponseParser.parseTracks(null), isEmpty);
      expect(ItunesResponseParser.parseTracks('   '), isEmpty);
    });
  });

  group('Utilities', () {
    test('ArtworkUrlHelper resizes artwork URL cleanly', () {
      expect(
        ArtworkUrlHelper.resize(
          'https://example.com/source/100x100bb.jpg',
          600,
        ),
        'https://example.com/source/600x600bb.jpg',
      );
      expect(ArtworkUrlHelper.resize(null, 300), isNull);
    });

    test('DurationFormatter formats m:ss', () {
      expect(DurationFormatter.format(Duration.zero), '0:00');
      expect(DurationFormatter.format(const Duration(seconds: 15)), '0:15');
      expect(DurationFormatter.format(const Duration(seconds: 30)), '0:30');
      expect(
        DurationFormatter.format(const Duration(minutes: 3, seconds: 4)),
        '3:04',
      );
    });
  });
}

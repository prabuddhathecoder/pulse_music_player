import '../../core/utils/artwork_url_helper.dart';

/// Immutable domain model representing a music track from iTunes Search API.
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    this.artworkUrl,
    this.previewUrl,
    this.duration = const Duration(seconds: 30),
    this.genre,
    this.releaseDate,
  });

  final int id;
  final String title;
  final String artist;
  final String album;
  final String? artworkUrl;
  final String? previewUrl;
  final Duration duration;
  final String? genre;
  final String? releaseDate;

  /// Whether this track has a valid playable preview URL.
  bool get hasPreview => previewUrl != null && previewUrl!.trim().isNotEmpty;

  /// Returns an upscaled artwork URL for thumbnails or full-screen display.
  String? artworkForSize(int size) => ArtworkUrlHelper.resize(artworkUrl, size);

  factory Track.fromItunesJson(Map<String, dynamic> json) {
    final rawTrackId = json['trackId'];
    final id = rawTrackId is int
        ? rawTrackId
        : int.tryParse(rawTrackId?.toString() ?? '') ??
              '${json['trackName']}_${json['artistName']}'.hashCode;

    final rawTitle = (json['trackName'] as String?)?.trim();
    final rawArtist = (json['artistName'] as String?)?.trim();
    final rawAlbum = (json['collectionName'] as String?)?.trim();
    final rawArtwork =
        (json['artworkUrl100'] as String?)?.trim() ??
        (json['artworkUrl60'] as String?)?.trim();
    final rawPreview = (json['previewUrl'] as String?)?.trim();
    final rawGenre = (json['primaryGenreName'] as String?)?.trim();
    final rawReleaseDate = (json['releaseDate'] as String?)?.trim();

    // iTunes 30s previews are capped at ~30s even though full trackTimeMillis is longer.
    const previewDuration = Duration(seconds: 30);

    return Track(
      id: id,
      title: (rawTitle != null && rawTitle.isNotEmpty)
          ? rawTitle
          : 'Unknown Track',
      artist: (rawArtist != null && rawArtist.isNotEmpty)
          ? rawArtist
          : 'Unknown Artist',
      album: (rawAlbum != null && rawAlbum.isNotEmpty) ? rawAlbum : 'Single',
      artworkUrl: (rawArtwork != null && rawArtwork.isNotEmpty)
          ? rawArtwork
          : null,
      previewUrl: (rawPreview != null && rawPreview.isNotEmpty)
          ? rawPreview
          : null,
      duration: previewDuration,
      genre: (rawGenre != null && rawGenre.isNotEmpty) ? rawGenre : null,
      releaseDate: (rawReleaseDate != null && rawReleaseDate.isNotEmpty)
          ? rawReleaseDate
          : null,
    );
  }

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? 'Unknown Track',
      artist: json['artist'] as String? ?? 'Unknown Artist',
      album: json['album'] as String? ?? 'Single',
      artworkUrl: json['artworkUrl'] as String?,
      previewUrl: json['previewUrl'] as String?,
      duration: Duration(milliseconds: json['durationMs'] as int? ?? 30000),
      genre: json['genre'] as String?,
      releaseDate: json['releaseDate'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'artworkUrl': artworkUrl,
      'previewUrl': previewUrl,
      'durationMs': duration.inMilliseconds,
      'genre': genre,
      'releaseDate': releaseDate,
    };
  }

  Track copyWith({
    int? id,
    String? title,
    String? artist,
    String? album,
    String? artworkUrl,
    String? previewUrl,
    Duration? duration,
    String? genre,
    String? releaseDate,
  }) {
    return Track(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      previewUrl: previewUrl ?? this.previewUrl,
      duration: duration ?? this.duration,
      genre: genre ?? this.genre,
      releaseDate: releaseDate ?? this.releaseDate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Track && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

# Pulse Music Player

Pulse is a modern, responsive Flutter music discovery and 30-second preview player powered by the public iTunes Search API.

## Design Concept

Pulse embraces a **Nocturnal Studio** aesthetic—deep obsidian surfaces paired with electric violet and cyan accents, plus subtle time-of-day ambient header tints (morning gold, afternoon cyan, evening violet) and a crisp light-theme toggle. One detail I am particularly proud of is the **artwork-adaptive ambient Now Playing backdrop** combined with a **pure-Dart, race-condition-proof `PlaybackQueueManager`** that guarantees rapid taps never spawn overlapping audio streams or corrupt the queue.

## Key Features

- **Home / Discover**: Time-of-day greeting, mood filter pills (*For You*, *Chill*, *Electronic*, *Acoustic*, *Bollywood*), horizontal featured artwork carousel, vertical trending list, pull-to-refresh, and shimmer skeletons.
- **Debounced Search**: 400ms debounced search-as-you-type, Dio request cancellation + sequence IDs to prevent out-of-order responses, persistent recent searches (last 5, deduplicated, individually removable), and distinct idle/loading/results/empty/error states.
- **Real Audio Playback (`just_audio` + `audio_session`)**: 30-second preview streaming, play/pause, seek (`m:ss`), skip next/previous, shuffle, repeat modes (*Off / All / One*), audio focus interruption handling, and graceful handling of missing preview URLs.
- **Persistent Mini Player & Now Playing**: Global mini player docked above bottom navigation across tabs, Hero artwork transition to full-screen Now Playing, swipe-down to dismiss, and required iTunes attribution.
- **Library (Favorites & Play Queue)**: Locally persisted favorites (tapping plays the Favorites list as the queue) and interactive Play Queue with drag-to-reorder, swipe-to-remove, and *Clear Upcoming*.
- **Accessibility & Responsiveness**: Built with `flutter_screenutil`, verified down to 320dp width and 1.3x text scaling, >= 48x48dp touch targets, semantic labels, and designed artwork fallbacks.

## Tech Stack

- **Flutter & Dart** (Material 3)
- **Riverpod (`flutter_riverpod`)** for reactive state management
- **Just Audio (`just_audio`, `just_audio_windows`, `audio_session`)** for real audio playback
- **Dio (`dio`)** for iTunes Search API integration & request cancellation
- **GoRouter (`go_router`)** with `StatefulShellRoute.indexedStack`
- **ScreenUtil (`flutter_screenutil`)** for responsive sizing
- **SharedPreferences (`shared_preferences`)** for persistence
- **CachedNetworkImage (`cached_network_image`) & Shimmer (`shimmer`)**

## Architecture & Folder Structure

MVVM-inspired clean feature-first structure:

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   └── theme/
├── core/
│   ├── network/        # Dio client, TTL cache, API exceptions, text/javascript JSON parser
│   ├── services/       # AudioPlayerService, PersistenceService, ArtworkColorService
│   ├── utils/          # Debouncer, DurationFormatter, ArtworkUrlHelper
│   └── widgets/        # Reusable design-system components
├── features/
│   ├── home/           # HomeRepository, HomeNotifier, HomeScreen, skeletons
│   ├── search/         # SearchNotifier, SearchScreen
│   ├── player/         # Pure-Dart PlaybackQueueManager, PlayerNotifier, NowPlayingScreen
│   └── library/        # LibraryScreen (Favorites + Play Queue)
└── shared/
    ├── models/         # Track, PulsePlayerState, PulseRepeatMode
    └── providers/      # Core, Theme, and Favorites providers
```

## API Details

- Uses `https://itunes.apple.com/search` (`entity=song&media=music`).
- Parses `ResponseType.plain` safely via `ItunesResponseParser` to handle `text/javascript` content types.
- Implements a 10-minute in-memory TTL cache and batches Home discovery into 2 queries to respect iTunes' ~20 requests/minute rate limit, with explicit HTTP 403 error handling and Retry UI.

## How to Run

```bash
flutter pub get
flutter run
```

## How to Run Tests

```bash
flutter analyze
flutter test
```

## Known Limitations

- iTunes Search API provides 30-second previews only, and some catalog tracks do not include a `previewUrl` (displayed as *Preview unavailable* and skipped automatically).
- On Windows desktop, `just_audio_windows` is included; Android testing/packaging requires a connected Android device or emulator.

# StreamPlay — Flutter Video Player App

A modern, full-featured video player built with **Flutter** and Material 3.
StreamPlay ships with a real playable catalogue of open sample films, a
YouTube-style player, favourites, watch history and a polished dark/light UI —
no backend, account or API key needed.

**Author:** Md Rabbi Rayhan ([@rayhanappdev](https://github.com/rayhanappdev))

## Features

### Player
- ▶️ Streaming playback with the official `video_player` plugin
- ⏯️ Play / pause, seek bar with position + duration, buffering indicator
- ⏪⏩ ±10 second buttons **and** double-tap left/right to seek
- ⏭️ Next / previous video and an **Up next** rail (same category first)
- 🔁 Autoplay-next (toggleable) and loop-this-video mode
- 🐢 Playback speed: 0.25×, 0.5×, 0.75×, 1×, 1.25×, 1.5×, 1.75×, 2×
- 🔊 Volume slider with mute state, in a bottom-sheet settings panel
- ⛶ Fullscreen with landscape lock + immersive system UI
- ⚠️ Loading and error states with one-tap retry
- 👆 Tap to show/hide controls (auto-hide while playing)

### Catalogue & library
- 🎬 9 open sample streams (Big Buck Bunny, Sintel, Tears of Steel, …)
- 🔍 Live search across title, channel, category and description
- 🏷️ Category filter chips (Animation, Fantasy, Sci-Fi, Shorts)
- ❤️ Favourites with heart toggles on cards and in the player
- 🕘 Watch history (most-recent-first, clearable)
- 🔄 Pull-to-refresh feed, friendly empty states everywhere

### UI / UX
- 🎨 Material 3, brand red seed colour, dark theme by default
- 🌙 One-tap dark/light theme toggle (home app bar + settings)
- 🧭 Bottom navigation: Home · Library · Settings
- 🖼️ Thumbnail cards with gradient fallback, duration badge, channel avatar

## Screenshots

| Home feed | Player | Library |
|---|---|---|
| _Add screenshot_ | _Add screenshot_ | _Add screenshot_ |

> Run the app and drop screenshots into `docs/screenshots/` to fill this table.

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter (Dart) |
| UI | Material 3 |
| Playback | [`video_player`](https://pub.dev/packages/video_player) |
| State | [`provider`](https://pub.dev/packages/provider) (`ChangeNotifier`) |
| Streams | Public GTV sample MP4 bucket (HTTPS) |

## Project structure

```
lib/
├── main.dart                  # App entry, theme wiring, bottom-nav shell
├── data/
│   └── sample_videos.dart     # Playable catalogue + categories
├── models/
│   └── video_item.dart        # VideoItem model (JSON, search match)
├── providers/
│   └── app_state.dart         # Theme, search, favourites, history, queue
├── screens/
│   ├── home_screen.dart       # Search + chips + trending feed
│   ├── player_screen.dart     # Player, controls, settings sheet, up next
│   ├── library_screen.dart    # Favourites / history tabs
│   └── settings_screen.dart   # Appearance, playback, about
├── services/
│   └── player_service.dart    # VideoPlayerController wrapper
├── theme/
│   └── app_theme.dart         # Material 3 light/dark themes
├── utils/
│   └── format_utils.dart      # Duration/speed formatting, seek clamping
└── widgets/
    ├── video_card.dart        # Catalogue card
    ├── player_controls.dart   # Overlay playback controls
    ├── category_chips.dart    # Category filter
    └── empty_state.dart       # Empty-list placeholder
test/
├── app_state_test.dart        # Filters, favourites, history, queue
├── format_utils_test.dart     # Formatting + seek clamping
└── widget_test.dart           # Home feed + empty-state widget tests
android/                       # Android config (INTERNET permission, label)
```

## How to run

```bash
git clone https://github.com/rayhanappdev/flutter-video-player-app.git
cd flutter-video-player-app
flutter pub get
flutter run
```

If your Flutter version wants to regenerate platform files (e.g. the Gradle
wrapper jar), run `flutter create .` once — it will not touch `lib/`.

Verify the code:

```bash
flutter analyze
flutter test
```

## Roadmap

- [ ] Persist favourites/history with Hive or SharedPreferences
- [ ] Picture-in-picture and background audio
- [ ] Subtitle track selection
- [ ] Download for offline playback
- [ ] Cast to TV

## License

[MIT](LICENSE) © Md Rabbi Rayhan

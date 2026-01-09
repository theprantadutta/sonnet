# Sonnet

A premium music streaming app powered by the Spotify Web API, built with Flutter.

## Features

- **Spotify Authentication** - Secure OAuth 2.0 login with PKCE flow
- **Home Feed** - Personalized content with recently played, top mixes, and recommendations
- **Music Player** - Full-featured player with mini player and full-screen now playing view
- **Search** - Search across tracks, artists, albums, and playlists with debounced queries
- **Library** - Access your saved playlists, followed artists, and saved albums
- **Detail Pages** - Rich detail views for playlists, albums, and artists
- **Playback Controls** - Play, pause, skip, shuffle, repeat, and seek
- **Share** - Share tracks with friends

## Tech Stack

- **Flutter** - Cross-platform UI framework
- **flutter_bloc** - State management with BLoC pattern
- **go_router** - Declarative routing
- **dio** - HTTP client for API requests
- **cached_network_image** - Image caching
- **flutter_animate** - Smooth animations
- **flutter_secure_storage** - Secure token storage

## Architecture

The project follows Clean Architecture principles with feature-based organization:

```
lib/
├── core/
│   ├── constants/      # App theme, colors
│   ├── errors/         # Exception handling
│   ├── models/         # Shared data models
│   ├── network/        # API client, Spotify service
│   ├── router/         # App navigation
│   └── widgets/        # Shared widgets
├── features/
│   ├── auth/           # Authentication
│   ├── home/           # Home feed
│   ├── search/         # Search functionality
│   ├── library/        # User library
│   ├── player/         # Music player
│   ├── playlist/       # Playlist details
│   ├── album/          # Album details
│   ├── artist/         # Artist details
│   └── profile/        # User profile
└── main.dart
```

Each feature follows the structure:
- `data/` - Data sources and repository implementations
- `domain/` - Repository interfaces and use cases
- `presentation/` - BLoC, pages, and widgets

## Getting Started

### Prerequisites

- Flutter SDK (^3.10.7)
- Spotify Developer Account

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/sonnet.git
   cd sonnet
   ```

2. Create a Spotify app at [Spotify Developer Dashboard](https://developer.spotify.com/dashboard)

3. Configure your app's redirect URI:
   ```
   sonnet://callback
   ```

4. Create a `.env` file in the project root:
   ```env
   SPOTIFY_CLIENT_ID=your_client_id_here
   SPOTIFY_CLIENT_SECRET=your_client_secret_here
   SPOTIFY_REDIRECT_URI=sonnet://callback
   ```

5. Install dependencies:
   ```bash
   flutter pub get
   ```

6. Run the app:
   ```bash
   flutter run
   ```

## Configuration

### Android

Add the redirect URI scheme to `android/app/src/main/AndroidManifest.xml`:

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="sonnet" android:host="callback" />
</intent-filter>
```

### iOS

Add the URL scheme to `ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>sonnet</string>
        </array>
    </dict>
</array>
```

## Spotify API Scopes

The app requests the following Spotify API scopes:

- `user-read-private` - Read user profile
- `user-read-email` - Read user email
- `user-library-read` - Read saved content
- `user-library-modify` - Save/remove content
- `user-read-playback-state` - Read playback state
- `user-modify-playback-state` - Control playback
- `user-read-currently-playing` - Read currently playing
- `user-read-recently-played` - Read recently played
- `user-top-read` - Read top artists/tracks
- `playlist-read-private` - Read private playlists
- `playlist-read-collaborative` - Read collaborative playlists
- `streaming` - Stream music (requires Spotify Premium)

## Requirements

- Spotify Premium account required for playback control
- Active Spotify app/device required for remote playback

## License

This project is for educational purposes only. Spotify is a trademark of Spotify AB.

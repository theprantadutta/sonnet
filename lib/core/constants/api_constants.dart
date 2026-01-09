import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Spotify API constants and configuration.
///
/// Credentials are loaded from .env file for security.
/// Never commit actual credentials to version control.
class ApiConstants {
  ApiConstants._();

  // Spotify API Base URLs
  static const String spotifyApiBaseUrl = 'https://api.spotify.com/v1';
  static const String spotifyAuthUrl = 'https://accounts.spotify.com';
  static const String spotifyAuthEndpoint = '$spotifyAuthUrl/authorize';
  static const String spotifyTokenEndpoint = '$spotifyAuthUrl/api/token';

  // Environment Variables (loaded from .env)
  static String get spotifyClientId =>
      dotenv.env['SPOTIFY_CLIENT_ID'] ?? '';

  static String get spotifyRedirectUri =>
      dotenv.env['SPOTIFY_REDIRECT_URI'] ?? 'sonnet://callback';

  // OAuth Scopes
  static const List<String> spotifyScopes = [
    'user-read-private',
    'user-read-email',
    'user-top-read',
    'user-read-recently-played',
    'playlist-read-private',
    'playlist-read-collaborative',
    'playlist-modify-public',
    'playlist-modify-private',
    'user-library-read',
    'user-library-modify',
    'streaming',
    'user-read-playback-state',
    'user-modify-playback-state',
    'user-read-currently-playing',
  ];

  // API Endpoints
  static const String meEndpoint = '/me';
  static const String myTopTracksEndpoint = '/me/top/tracks';
  static const String myTopArtistsEndpoint = '/me/top/artists';
  static const String myPlaylistsEndpoint = '/me/playlists';
  static const String myRecentlyPlayedEndpoint = '/me/player/recently-played';
  static const String myLikedSongsEndpoint = '/me/tracks';
  static const String myFollowedArtistsEndpoint = '/me/following';
  static const String searchEndpoint = '/search';
  static const String playlistsEndpoint = '/playlists';
  static const String tracksEndpoint = '/tracks';
  static const String albumsEndpoint = '/albums';
  static const String artistsEndpoint = '/artists';
  static const String playerEndpoint = '/me/player';
  static const String featuredPlaylistsEndpoint = '/browse/featured-playlists';
  static const String categoriesEndpoint = '/browse/categories';

  // Time Ranges for Top Items
  static const String timeRangeShort = 'short_term'; // ~4 weeks
  static const String timeRangeMedium = 'medium_term'; // ~6 months
  static const String timeRangeLong = 'long_term'; // years

  // Pagination
  static const int defaultLimit = 20;
  static const int maxLimit = 50;

  // Cache Keys
  static const String accessTokenKey = 'spotify_access_token';
  static const String refreshTokenKey = 'spotify_refresh_token';
  static const String tokenExpiryKey = 'spotify_token_expiry';
  static const String userProfileKey = 'spotify_user_profile';
}

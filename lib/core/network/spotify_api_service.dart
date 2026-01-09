import '../constants/api_constants.dart';
import '../errors/exceptions.dart';
import 'api_client.dart';

/// Service for interacting with Spotify Web API.
///
/// Reference: https://developer.spotify.com/documentation/web-api
class SpotifyApiService {
  SpotifyApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;
  final String _baseUrl = ApiConstants.spotifyApiBaseUrl;

  // ============ User Profile ============

  /// Gets the current user's profile.
  /// GET /v1/me
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.meEndpoint}',
    );
    return response.data!;
  }

  // ============ User's Top Items ============

  /// Gets the current user's top tracks.
  /// GET /v1/me/top/tracks
  Future<Map<String, dynamic>> getTopTracks({
    String timeRange = ApiConstants.timeRangeLong,
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.myTopTracksEndpoint}',
      queryParameters: {
        'time_range': timeRange,
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  /// Gets the current user's top artists.
  /// GET /v1/me/top/artists
  Future<Map<String, dynamic>> getTopArtists({
    String timeRange = ApiConstants.timeRangeLong,
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.myTopArtistsEndpoint}',
      queryParameters: {
        'time_range': timeRange,
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  // ============ Recently Played ============

  /// Gets the current user's recently played tracks.
  /// GET /v1/me/player/recently-played
  Future<Map<String, dynamic>> getRecentlyPlayed({
    int limit = ApiConstants.defaultLimit,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.myRecentlyPlayedEndpoint}',
      queryParameters: {'limit': limit},
    );
    return response.data!;
  }

  // ============ User's Library ============

  /// Gets the current user's saved tracks (liked songs).
  /// GET /v1/me/tracks
  Future<Map<String, dynamic>> getSavedTracks({
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.myLikedSongsEndpoint}',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  /// Saves tracks to the user's library.
  /// PUT /v1/me/tracks
  Future<void> saveTracks(List<String> trackIds) async {
    await _apiClient.put(
      '$_baseUrl${ApiConstants.myLikedSongsEndpoint}',
      data: {'ids': trackIds},
    );
  }

  /// Removes tracks from the user's library.
  /// DELETE /v1/me/tracks
  Future<void> removeSavedTracks(List<String> trackIds) async {
    await _apiClient.delete(
      '$_baseUrl${ApiConstants.myLikedSongsEndpoint}',
      data: {'ids': trackIds},
    );
  }

  /// Checks if tracks are saved in user's library.
  /// GET /v1/me/tracks/contains
  Future<List<bool>> checkSavedTracks(List<String> trackIds) async {
    final response = await _apiClient.get<List<dynamic>>(
      '$_baseUrl${ApiConstants.myLikedSongsEndpoint}/contains',
      queryParameters: {'ids': trackIds.join(',')},
    );
    return response.data!.cast<bool>();
  }

  // ============ Playlists ============

  /// Gets the current user's playlists.
  /// GET /v1/me/playlists
  Future<Map<String, dynamic>> getUserPlaylists({
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.myPlaylistsEndpoint}',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  /// Gets a playlist by ID.
  /// GET /v1/playlists/{playlist_id}
  Future<Map<String, dynamic>> getPlaylist(String playlistId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.playlistsEndpoint}/$playlistId',
    );
    return response.data!;
  }

  /// Gets a playlist's tracks.
  /// GET /v1/playlists/{playlist_id}/tracks
  Future<Map<String, dynamic>> getPlaylistTracks(
    String playlistId, {
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.playlistsEndpoint}/$playlistId/tracks',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  /// Creates a new playlist.
  /// POST /v1/users/{user_id}/playlists
  Future<Map<String, dynamic>> createPlaylist(
    String userId,
    String name, {
    String? description,
    bool public = false,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '$_baseUrl/users/$userId/playlists',
      data: {
        'name': name,
        'description': description ?? '',
        'public': public,
      },
    );
    return response.data!;
  }

  /// Adds tracks to a playlist.
  /// POST /v1/playlists/{playlist_id}/tracks
  Future<void> addTracksToPlaylist(
    String playlistId,
    List<String> trackUris,
  ) async {
    await _apiClient.post(
      '$_baseUrl${ApiConstants.playlistsEndpoint}/$playlistId/tracks',
      data: {'uris': trackUris},
    );
  }

  /// Removes tracks from a playlist.
  /// DELETE /v1/playlists/{playlist_id}/tracks
  Future<void> removeTracksFromPlaylist(
    String playlistId,
    List<String> trackUris,
  ) async {
    await _apiClient.delete(
      '$_baseUrl${ApiConstants.playlistsEndpoint}/$playlistId/tracks',
      data: {
        'tracks': trackUris.map((uri) => {'uri': uri}).toList(),
      },
    );
  }

  // ============ Search ============

  /// Searches for items on Spotify.
  /// GET /v1/search
  Future<Map<String, dynamic>> search(
    String query, {
    List<String> types = const ['track', 'artist', 'album', 'playlist'],
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.searchEndpoint}',
      queryParameters: {
        'q': query,
        'type': types.join(','),
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  // ============ Tracks ============

  /// Gets a track by ID.
  /// GET /v1/tracks/{id}
  Future<Map<String, dynamic>> getTrack(String trackId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.tracksEndpoint}/$trackId',
    );
    return response.data!;
  }

  /// Gets multiple tracks by IDs.
  /// GET /v1/tracks
  Future<Map<String, dynamic>> getTracks(List<String> trackIds) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.tracksEndpoint}',
      queryParameters: {'ids': trackIds.join(',')},
    );
    return response.data!;
  }

  // ============ Albums ============

  /// Gets an album by ID.
  /// GET /v1/albums/{id}
  Future<Map<String, dynamic>> getAlbum(String albumId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.albumsEndpoint}/$albumId',
    );
    return response.data!;
  }

  /// Gets an album's tracks.
  /// GET /v1/albums/{id}/tracks
  Future<Map<String, dynamic>> getAlbumTracks(
    String albumId, {
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.albumsEndpoint}/$albumId/tracks',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  // ============ Artists ============

  /// Gets an artist by ID.
  /// GET /v1/artists/{id}
  Future<Map<String, dynamic>> getArtist(String artistId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.artistsEndpoint}/$artistId',
    );
    return response.data!;
  }

  /// Gets an artist's top tracks.
  /// GET /v1/artists/{id}/top-tracks
  Future<Map<String, dynamic>> getArtistTopTracks(
    String artistId, {
    String market = 'US',
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.artistsEndpoint}/$artistId/top-tracks',
      queryParameters: {'market': market},
    );
    return response.data!;
  }

  /// Gets an artist's albums.
  /// GET /v1/artists/{id}/albums
  Future<Map<String, dynamic>> getArtistAlbums(
    String artistId, {
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.artistsEndpoint}/$artistId/albums',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  /// Gets the current user's followed artists.
  /// GET /v1/me/following
  Future<Map<String, dynamic>> getFollowedArtists({
    int limit = ApiConstants.defaultLimit,
    String? after,
  }) async {
    final queryParams = <String, dynamic>{
      'type': 'artist',
      'limit': limit,
    };
    if (after != null) {
      queryParams['after'] = after;
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.myFollowedArtistsEndpoint}',
      queryParameters: queryParams,
    );
    return response.data!;
  }

  // ============ Browse ============

  /// Gets featured playlists.
  /// GET /v1/browse/featured-playlists
  Future<Map<String, dynamic>> getFeaturedPlaylists({
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.featuredPlaylistsEndpoint}',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  /// Gets browse categories.
  /// GET /v1/browse/categories
  Future<Map<String, dynamic>> getCategories({
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.categoriesEndpoint}',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  /// Gets a category's playlists.
  /// GET /v1/browse/categories/{category_id}/playlists
  Future<Map<String, dynamic>> getCategoryPlaylists(
    String categoryId, {
    int limit = ApiConstants.defaultLimit,
    int offset = 0,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.categoriesEndpoint}/$categoryId/playlists',
      queryParameters: {
        'limit': limit,
        'offset': offset,
      },
    );
    return response.data!;
  }

  // ============ Player ============

  /// Gets information about the user's current playback.
  /// GET /v1/me/player
  Future<Map<String, dynamic>?> getPlaybackState() async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '$_baseUrl${ApiConstants.playerEndpoint}',
      );
      return response.data;
    } on SpotifyApiException catch (e) {
      if (e.statusCode == 204) {
        return null; // No active playback
      }
      rethrow;
    }
  }

  /// Starts or resumes playback.
  /// PUT /v1/me/player/play
  Future<void> play({
    String? deviceId,
    String? contextUri,
    List<String>? uris,
    int? offsetPosition,
  }) async {
    final data = <String, dynamic>{};
    if (contextUri != null) data['context_uri'] = contextUri;
    if (uris != null) data['uris'] = uris;
    if (offsetPosition != null) {
      data['offset'] = {'position': offsetPosition};
    }

    await _apiClient.put(
      '$_baseUrl${ApiConstants.playerEndpoint}/play',
      data: data.isNotEmpty ? data : null,
      queryParameters: deviceId != null ? {'device_id': deviceId} : null,
    );
  }

  /// Pauses playback.
  /// PUT /v1/me/player/pause
  Future<void> pause({String? deviceId}) async {
    await _apiClient.put(
      '$_baseUrl${ApiConstants.playerEndpoint}/pause',
      queryParameters: deviceId != null ? {'device_id': deviceId} : null,
    );
  }

  /// Skips to next track.
  /// POST /v1/me/player/next
  Future<void> skipToNext({String? deviceId}) async {
    await _apiClient.post(
      '$_baseUrl${ApiConstants.playerEndpoint}/next',
      queryParameters: deviceId != null ? {'device_id': deviceId} : null,
    );
  }

  /// Skips to previous track.
  /// POST /v1/me/player/previous
  Future<void> skipToPrevious({String? deviceId}) async {
    await _apiClient.post(
      '$_baseUrl${ApiConstants.playerEndpoint}/previous',
      queryParameters: deviceId != null ? {'device_id': deviceId} : null,
    );
  }

  /// Seeks to position in currently playing track.
  /// PUT /v1/me/player/seek
  Future<void> seekTo(int positionMs, {String? deviceId}) async {
    await _apiClient.put(
      '$_baseUrl${ApiConstants.playerEndpoint}/seek',
      queryParameters: {
        'position_ms': positionMs,
        if (deviceId != null) 'device_id': deviceId,
      },
    );
  }

  /// Sets repeat mode.
  /// PUT /v1/me/player/repeat
  Future<void> setRepeatMode(String state, {String? deviceId}) async {
    await _apiClient.put(
      '$_baseUrl${ApiConstants.playerEndpoint}/repeat',
      queryParameters: {
        'state': state, // 'track', 'context', or 'off'
        if (deviceId != null) 'device_id': deviceId,
      },
    );
  }

  /// Toggles shuffle.
  /// PUT /v1/me/player/shuffle
  Future<void> setShuffle(bool state, {String? deviceId}) async {
    await _apiClient.put(
      '$_baseUrl${ApiConstants.playerEndpoint}/shuffle',
      queryParameters: {
        'state': state,
        if (deviceId != null) 'device_id': deviceId,
      },
    );
  }

  /// Sets playback volume.
  /// PUT /v1/me/player/volume
  Future<void> setVolume(int volumePercent, {String? deviceId}) async {
    await _apiClient.put(
      '$_baseUrl${ApiConstants.playerEndpoint}/volume',
      queryParameters: {
        'volume_percent': volumePercent,
        if (deviceId != null) 'device_id': deviceId,
      },
    );
  }

  /// Gets available devices.
  /// GET /v1/me/player/devices
  Future<Map<String, dynamic>> getAvailableDevices() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '$_baseUrl${ApiConstants.playerEndpoint}/devices',
    );
    return response.data!;
  }
}

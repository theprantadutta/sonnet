import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';

/// Remote data source for playlist operations.
abstract class PlaylistRemoteDataSource {
  /// Gets a playlist by ID.
  Future<Playlist> getPlaylist(String playlistId);

  /// Gets a playlist's tracks.
  Future<List<Track>> getPlaylistTracks(String playlistId);
}

/// Implementation of [PlaylistRemoteDataSource].
class PlaylistRemoteDataSourceImpl implements PlaylistRemoteDataSource {
  PlaylistRemoteDataSourceImpl({required SpotifyApiService apiService})
      : _apiService = apiService;

  final SpotifyApiService _apiService;

  @override
  Future<Playlist> getPlaylist(String playlistId) async {
    final response = await _apiService.getPlaylist(playlistId);
    return Playlist.fromJson(response);
  }

  @override
  Future<List<Track>> getPlaylistTracks(String playlistId) async {
    final response = await _apiService.getPlaylistTracks(playlistId, limit: 50);
    final items = response['items'] as List<dynamic>? ?? [];

    return items
        .where((item) => item['track'] != null)
        .map((item) => Track.fromJson(item['track'] as Map<String, dynamic>))
        .toList();
  }
}

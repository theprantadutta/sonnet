import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';

/// Remote data source for library feature.
abstract class LibraryRemoteDataSource {
  Future<List<Playlist>> getUserPlaylists({int limit, int offset});
  Future<List<Track>> getLikedSongs({int limit, int offset});
  Future<List<Artist>> getFollowedArtists({int limit});
  Future<List<Album>> getSavedAlbums({int limit, int offset});
}

/// Implementation of [LibraryRemoteDataSource].
class LibraryRemoteDataSourceImpl implements LibraryRemoteDataSource {
  LibraryRemoteDataSourceImpl({required SpotifyApiService apiService})
      : _apiService = apiService;

  final SpotifyApiService _apiService;

  @override
  Future<List<Playlist>> getUserPlaylists({
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _apiService.getUserPlaylists(
      limit: limit,
      offset: offset,
    );

    final items = response['items'] as List? ?? [];
    return items
        .map((item) => Playlist.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Track>> getLikedSongs({
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _apiService.getSavedTracks(
      limit: limit,
      offset: offset,
    );

    final items = response['items'] as List? ?? [];
    return items.map((item) {
      final track = item['track'] as Map<String, dynamic>;
      return Track.fromJson(track);
    }).toList();
  }

  @override
  Future<List<Artist>> getFollowedArtists({int limit = 20}) async {
    final response = await _apiService.getFollowedArtists(limit: limit);

    final artists = response['artists'] as Map<String, dynamic>?;
    final items = artists?['items'] as List? ?? [];
    return items
        .map((item) => Artist.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Album>> getSavedAlbums({
    int limit = 20,
    int offset = 0,
  }) async {
    // Note: Spotify API doesn't have a direct saved albums endpoint in our service
    // For now, return empty list - could be added to SpotifyApiService
    return [];
  }
}

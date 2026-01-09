import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';

/// Remote data source for album operations.
abstract class AlbumRemoteDataSource {
  /// Gets an album by ID.
  Future<Album> getAlbum(String albumId);

  /// Gets an album's tracks.
  Future<List<Track>> getAlbumTracks(String albumId);
}

/// Implementation of [AlbumRemoteDataSource].
class AlbumRemoteDataSourceImpl implements AlbumRemoteDataSource {
  AlbumRemoteDataSourceImpl({required SpotifyApiService apiService})
      : _apiService = apiService;

  final SpotifyApiService _apiService;

  @override
  Future<Album> getAlbum(String albumId) async {
    final response = await _apiService.getAlbum(albumId);
    return Album.fromJson(response);
  }

  @override
  Future<List<Track>> getAlbumTracks(String albumId) async {
    final response = await _apiService.getAlbumTracks(albumId, limit: 50);
    final items = response['items'] as List<dynamic>? ?? [];

    // Album tracks don't include album info, so we need to fetch the album
    final album = await getAlbum(albumId);

    return items.map((item) {
      final trackJson = item as Map<String, dynamic>;
      // Add album info to the track
      trackJson['album'] = {
        'id': album.id,
        'name': album.name,
        'images': album.imageUrl != null
            ? [
                {'url': album.imageUrl}
              ]
            : [],
        'artists': album.artists.map((a) => a.toJson()).toList(),
      };
      return Track.fromJson(trackJson);
    }).toList();
  }
}

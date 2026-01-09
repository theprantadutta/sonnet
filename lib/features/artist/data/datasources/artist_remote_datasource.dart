import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';

/// Remote data source for artist operations.
abstract class ArtistRemoteDataSource {
  /// Gets an artist by ID.
  Future<Artist> getArtist(String artistId);

  /// Gets an artist's top tracks.
  Future<List<Track>> getArtistTopTracks(String artistId);

  /// Gets an artist's albums.
  Future<List<Album>> getArtistAlbums(String artistId);
}

/// Implementation of [ArtistRemoteDataSource].
class ArtistRemoteDataSourceImpl implements ArtistRemoteDataSource {
  ArtistRemoteDataSourceImpl({required SpotifyApiService apiService})
      : _apiService = apiService;

  final SpotifyApiService _apiService;

  @override
  Future<Artist> getArtist(String artistId) async {
    final response = await _apiService.getArtist(artistId);
    return Artist.fromJson(response);
  }

  @override
  Future<List<Track>> getArtistTopTracks(String artistId) async {
    final response = await _apiService.getArtistTopTracks(artistId);
    final tracks = response['tracks'] as List<dynamic>? ?? [];

    return tracks
        .map((track) => Track.fromJson(track as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Album>> getArtistAlbums(String artistId) async {
    final response = await _apiService.getArtistAlbums(artistId, limit: 20);
    final items = response['items'] as List<dynamic>? ?? [];

    return items
        .map((item) => Album.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

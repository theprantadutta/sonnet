import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';

/// Remote data source for home feature.
abstract class HomeRemoteDataSource {
  Future<List<Track>> getTopTracks({String timeRange, int limit});
  Future<List<Track>> getRecentlyPlayed({int limit});
  Future<List<Playlist>> getFeaturedPlaylists({int limit});
  Future<List<Playlist>> getUserPlaylists({int limit});
}

/// Implementation of [HomeRemoteDataSource].
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl({required SpotifyApiService apiService})
      : _apiService = apiService;

  final SpotifyApiService _apiService;

  @override
  Future<List<Track>> getTopTracks({
    String timeRange = 'medium_term',
    int limit = 20,
  }) async {
    final response = await _apiService.getTopTracks(
      timeRange: timeRange,
      limit: limit,
    );

    final items = response['items'] as List?;
    if (items == null) return [];

    return items
        .map((item) => Track.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Track>> getRecentlyPlayed({int limit = 20}) async {
    final response = await _apiService.getRecentlyPlayed(limit: limit);

    final items = response['items'] as List?;
    if (items == null) return [];

    return items.map((item) {
      final track = item['track'] as Map<String, dynamic>;
      return Track.fromJson(track);
    }).toList();
  }

  @override
  Future<List<Playlist>> getFeaturedPlaylists({int limit = 10}) async {
    final response = await _apiService.getFeaturedPlaylists(limit: limit);

    final playlists = response['playlists'] as Map<String, dynamic>?;
    final items = playlists?['items'] as List?;
    if (items == null) return [];

    return items
        .map((item) => Playlist.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Playlist>> getUserPlaylists({int limit = 10}) async {
    final response = await _apiService.getUserPlaylists(limit: limit);

    final items = response['items'] as List?;
    if (items == null) return [];

    return items
        .map((item) => Playlist.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';

/// Search results model.
class SearchResults {
  const SearchResults({
    this.tracks = const [],
    this.artists = const [],
    this.albums = const [],
    this.playlists = const [],
  });

  final List<Track> tracks;
  final List<Artist> artists;
  final List<Album> albums;
  final List<Playlist> playlists;

  bool get isEmpty =>
      tracks.isEmpty &&
      artists.isEmpty &&
      albums.isEmpty &&
      playlists.isEmpty;
}

/// Remote data source for search feature.
abstract class SearchRemoteDataSource {
  Future<SearchResults> search(String query, {int limit});
  Future<List<Category>> getCategories({int limit});
}

/// Implementation of [SearchRemoteDataSource].
class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  SearchRemoteDataSourceImpl({required SpotifyApiService apiService})
      : _apiService = apiService;

  final SpotifyApiService _apiService;

  @override
  Future<SearchResults> search(String query, {int limit = 10}) async {
    if (query.trim().isEmpty) {
      return const SearchResults();
    }

    final response = await _apiService.search(query, limit: limit);

    // Parse tracks
    final tracksData = response['tracks'] as Map<String, dynamic>?;
    final trackItems = tracksData?['items'] as List? ?? [];
    final tracks = trackItems
        .map((item) => Track.fromJson(item as Map<String, dynamic>))
        .toList();

    // Parse artists
    final artistsData = response['artists'] as Map<String, dynamic>?;
    final artistItems = artistsData?['items'] as List? ?? [];
    final artists = artistItems
        .map((item) => Artist.fromJson(item as Map<String, dynamic>))
        .toList();

    // Parse albums
    final albumsData = response['albums'] as Map<String, dynamic>?;
    final albumItems = albumsData?['items'] as List? ?? [];
    final albums = albumItems
        .map((item) => Album.fromJson(item as Map<String, dynamic>))
        .toList();

    // Parse playlists
    final playlistsData = response['playlists'] as Map<String, dynamic>?;
    final playlistItems = playlistsData?['items'] as List? ?? [];
    final playlists = playlistItems
        .map((item) => Playlist.fromJson(item as Map<String, dynamic>))
        .toList();

    return SearchResults(
      tracks: tracks,
      artists: artists,
      albums: albums,
      playlists: playlists,
    );
  }

  @override
  Future<List<Category>> getCategories({int limit = 20}) async {
    final response = await _apiService.getCategories(limit: limit);

    final categories = response['categories'] as Map<String, dynamic>?;
    final items = categories?['items'] as List? ?? [];

    return items
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

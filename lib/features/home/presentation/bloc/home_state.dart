part of 'home_bloc.dart';

/// Enum representing home loading status.
enum HomeStatus {
  initial,
  loading,
  loaded,
  error,
}

/// State class for home.
class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.topTracks = const [],
    this.recentlyPlayed = const [],
    this.featuredPlaylists = const [],
    this.userPlaylists = const [],
    this.errorMessage,
  });

  final HomeStatus status;
  final List<Track> topTracks;
  final List<Track> recentlyPlayed;
  final List<Playlist> featuredPlaylists;
  final List<Playlist> userPlaylists;
  final String? errorMessage;

  /// Creates a copy with updated fields.
  HomeState copyWith({
    HomeStatus? status,
    List<Track>? topTracks,
    List<Track>? recentlyPlayed,
    List<Playlist>? featuredPlaylists,
    List<Playlist>? userPlaylists,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      topTracks: topTracks ?? this.topTracks,
      recentlyPlayed: recentlyPlayed ?? this.recentlyPlayed,
      featuredPlaylists: featuredPlaylists ?? this.featuredPlaylists,
      userPlaylists: userPlaylists ?? this.userPlaylists,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        topTracks,
        recentlyPlayed,
        featuredPlaylists,
        userPlaylists,
        errorMessage,
      ];
}

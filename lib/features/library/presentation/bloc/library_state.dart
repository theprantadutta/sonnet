import 'package:equatable/equatable.dart';
import '../../../../core/models/track_model.dart';
import 'library_event.dart';

/// Status of library operations.
enum LibraryStatus { initial, loading, loaded, error }

/// State for the library BLoC.
class LibraryState extends Equatable {
  const LibraryState({
    this.status = LibraryStatus.initial,
    this.filter = LibraryFilter.playlists,
    this.playlists = const [],
    this.likedSongsCount = 0,
    this.followedArtists = const [],
    this.savedAlbums = const [],
    this.errorMessage,
  });

  final LibraryStatus status;
  final LibraryFilter filter;
  final List<Playlist> playlists;
  final int likedSongsCount;
  final List<Artist> followedArtists;
  final List<Album> savedAlbums;
  final String? errorMessage;

  LibraryState copyWith({
    LibraryStatus? status,
    LibraryFilter? filter,
    List<Playlist>? playlists,
    int? likedSongsCount,
    List<Artist>? followedArtists,
    List<Album>? savedAlbums,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LibraryState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      playlists: playlists ?? this.playlists,
      likedSongsCount: likedSongsCount ?? this.likedSongsCount,
      followedArtists: followedArtists ?? this.followedArtists,
      savedAlbums: savedAlbums ?? this.savedAlbums,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        filter,
        playlists,
        likedSongsCount,
        followedArtists,
        savedAlbums,
        errorMessage,
      ];
}

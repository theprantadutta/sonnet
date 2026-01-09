import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/library_repository.dart';
import 'library_event.dart';
import 'library_state.dart';

/// BLoC for managing library functionality.
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  LibraryBloc({required LibraryRepository libraryRepository})
      : _libraryRepository = libraryRepository,
        super(const LibraryState()) {
    on<LibraryLoadRequested>(_onLoadRequested);
    on<LibraryRefreshRequested>(_onRefreshRequested);
    on<LibraryFilterChanged>(_onFilterChanged);
  }

  final LibraryRepository _libraryRepository;

  Future<void> _onLoadRequested(
    LibraryLoadRequested event,
    Emitter<LibraryState> emit,
  ) async {
    emit(state.copyWith(status: LibraryStatus.loading, clearError: true));

    // Load playlists
    final playlistsResult = await _libraryRepository.getUserPlaylists();

    // Load followed artists
    final artistsResult = await _libraryRepository.getFollowedArtists();

    playlistsResult.fold(
      (failure) => emit(state.copyWith(
        status: LibraryStatus.error,
        errorMessage: failure.message,
      )),
      (playlists) {
        artistsResult.fold(
          (failure) => emit(state.copyWith(
            status: LibraryStatus.loaded,
            playlists: playlists,
          )),
          (artists) => emit(state.copyWith(
            status: LibraryStatus.loaded,
            playlists: playlists,
            followedArtists: artists,
          )),
        );
      },
    );
  }

  Future<void> _onRefreshRequested(
    LibraryRefreshRequested event,
    Emitter<LibraryState> emit,
  ) async {
    // Keep existing data while refreshing
    final playlistsResult = await _libraryRepository.getUserPlaylists();
    final artistsResult = await _libraryRepository.getFollowedArtists();

    playlistsResult.fold(
      (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
      (playlists) {
        artistsResult.fold(
          (failure) => emit(state.copyWith(
            playlists: playlists,
          )),
          (artists) => emit(state.copyWith(
            playlists: playlists,
            followedArtists: artists,
          )),
        );
      },
    );
  }

  void _onFilterChanged(
    LibraryFilterChanged event,
    Emitter<LibraryState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }
}

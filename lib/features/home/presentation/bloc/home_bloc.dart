import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/models/track_model.dart';
import '../../domain/repositories/home_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

/// BLoC for managing home state.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required HomeRepository homeRepository})
      : _homeRepository = homeRepository,
        super(const HomeState()) {
    on<HomeLoadRequested>(_onHomeLoadRequested);
    on<HomeRefreshRequested>(_onHomeRefreshRequested);
  }

  final HomeRepository _homeRepository;

  Future<void> _onHomeLoadRequested(
    HomeLoadRequested event,
    Emitter<HomeState> emit,
  ) async {
    if (state.status == HomeStatus.loading) return;

    emit(state.copyWith(status: HomeStatus.loading));

    await _loadAllData(emit);
  }

  Future<void> _onHomeRefreshRequested(
    HomeRefreshRequested event,
    Emitter<HomeState> emit,
  ) async {
    await _loadAllData(emit);
  }

  Future<void> _loadAllData(Emitter<HomeState> emit) async {
    // Load all data concurrently
    final results = await Future.wait([
      _homeRepository.getTopTracks(limit: 10),
      _homeRepository.getRecentlyPlayed(limit: 10),
      _homeRepository.getFeaturedPlaylists(limit: 10),
      _homeRepository.getUserPlaylists(limit: 6),
    ]);

    final topTracksResult = results[0];
    final recentlyPlayedResult = results[1];
    final featuredPlaylistsResult = results[2];
    final userPlaylistsResult = results[3];

    // Check for errors
    String? errorMessage;

    final topTracks = topTracksResult.fold(
      (failure) {
        errorMessage ??= failure.message;
        return state.topTracks;
      },
      (tracks) => tracks as List<Track>,
    );

    final recentlyPlayed = recentlyPlayedResult.fold(
      (failure) {
        errorMessage ??= failure.message;
        return state.recentlyPlayed;
      },
      (tracks) => tracks as List<Track>,
    );

    final featuredPlaylists = featuredPlaylistsResult.fold(
      (failure) {
        errorMessage ??= failure.message;
        return state.featuredPlaylists;
      },
      (playlists) => playlists as List<Playlist>,
    );

    final userPlaylists = userPlaylistsResult.fold(
      (failure) {
        errorMessage ??= failure.message;
        return state.userPlaylists;
      },
      (playlists) => playlists as List<Playlist>,
    );

    // Determine final status
    final hasData = topTracks.isNotEmpty ||
        recentlyPlayed.isNotEmpty ||
        featuredPlaylists.isNotEmpty ||
        userPlaylists.isNotEmpty;

    final status = hasData
        ? HomeStatus.loaded
        : (errorMessage != null ? HomeStatus.error : HomeStatus.loaded);

    emit(state.copyWith(
      status: status,
      topTracks: topTracks,
      recentlyPlayed: recentlyPlayed,
      featuredPlaylists: featuredPlaylists,
      userPlaylists: userPlaylists,
      errorMessage: errorMessage,
    ));
  }
}

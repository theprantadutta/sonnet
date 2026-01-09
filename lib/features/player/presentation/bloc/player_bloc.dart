import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';
import 'player_event.dart';
import 'player_state.dart';

/// BLoC for managing music playback.
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc({required SpotifyApiService apiService})
      : _apiService = apiService,
        super(const PlayerState()) {
    on<PlayerPlayTrack>(_onPlayTrack);
    on<PlayerPlayContext>(_onPlayContext);
    on<PlayerPause>(_onPause);
    on<PlayerResume>(_onResume);
    on<PlayerSkipNext>(_onSkipNext);
    on<PlayerSkipPrevious>(_onSkipPrevious);
    on<PlayerSeekTo>(_onSeekTo);
    on<PlayerToggleShuffle>(_onToggleShuffle);
    on<PlayerCycleRepeat>(_onCycleRepeat);
    on<PlayerRefreshState>(_onRefreshState);
    on<PlayerToggleLike>(_onToggleLike);

    // Start periodic state refresh when there's active playback
    _startPositionTimer();
  }

  final SpotifyApiService _apiService;
  Timer? _positionTimer;

  void _startPositionTimer() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (state.isPlaying && state.hasActivePlayback) {
          // Update position locally for smooth progress
          final newPosition = state.positionMs + 1000;
          if (newPosition <= state.durationMs) {
            // Emit state update without triggering full event
            // ignore: invalid_use_of_visible_for_testing_member
            emit(state.copyWith(positionMs: newPosition));
          }
        }
      },
    );
  }

  Future<void> _onPlayTrack(
    PlayerPlayTrack event,
    Emitter<PlayerState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      // Build URIs list if we have a track list
      List<String>? uris;
      if (event.tracks != null && event.tracks!.isNotEmpty) {
        uris = event.tracks!
            .where((t) => t.uri != null)
            .map((t) => t.uri!)
            .toList();
      } else if (event.track.uri != null) {
        uris = [event.track.uri!];
      }

      await _apiService.play(
        contextUri: event.contextUri,
        uris: event.contextUri == null ? uris : null,
      );

      emit(state.copyWith(
        currentTrack: event.track,
        isPlaying: true,
        positionMs: 0,
        durationMs: event.track.durationMs,
        isLoading: false,
        queue: event.tracks ?? [event.track],
      ));

      // Check if track is liked
      _checkTrackLikeStatus(event.track.id);
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to play track: ${e.toString()}',
      ));
    }
  }

  Future<void> _onPlayContext(
    PlayerPlayContext event,
    Emitter<PlayerState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      await _apiService.play(
        contextUri: event.contextUri,
        offsetPosition: event.offsetPosition,
      );

      // Fetch current playback state to get track info
      await _fetchPlaybackState(emit);
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to play: ${e.toString()}',
      ));
    }
  }

  Future<void> _onPause(
    PlayerPause event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      await _apiService.pause();
      emit(state.copyWith(isPlaying: false));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to pause: ${e.toString()}',
      ));
    }
  }

  Future<void> _onResume(
    PlayerResume event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      await _apiService.play();
      emit(state.copyWith(isPlaying: true));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to resume: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSkipNext(
    PlayerSkipNext event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      await _apiService.skipToNext();
      // Wait a bit for Spotify to update
      await Future.delayed(const Duration(milliseconds: 300));
      await _fetchPlaybackState(emit);
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to skip: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSkipPrevious(
    PlayerSkipPrevious event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      await _apiService.skipToPrevious();
      // Wait a bit for Spotify to update
      await Future.delayed(const Duration(milliseconds: 300));
      await _fetchPlaybackState(emit);
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to skip: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSeekTo(
    PlayerSeekTo event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      await _apiService.seekTo(event.positionMs);
      emit(state.copyWith(positionMs: event.positionMs));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to seek: ${e.toString()}',
      ));
    }
  }

  Future<void> _onToggleShuffle(
    PlayerToggleShuffle event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      final newState = !state.isShuffled;
      await _apiService.setShuffle(newState);
      emit(state.copyWith(isShuffled: newState));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to toggle shuffle: ${e.toString()}',
      ));
    }
  }

  Future<void> _onCycleRepeat(
    PlayerCycleRepeat event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      RepeatMode newMode;
      String apiState;

      switch (state.repeatMode) {
        case RepeatMode.off:
          newMode = RepeatMode.context;
          apiState = 'context';
          break;
        case RepeatMode.context:
          newMode = RepeatMode.track;
          apiState = 'track';
          break;
        case RepeatMode.track:
          newMode = RepeatMode.off;
          apiState = 'off';
          break;
      }

      await _apiService.setRepeatMode(apiState);
      emit(state.copyWith(repeatMode: newMode));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to set repeat: ${e.toString()}',
      ));
    }
  }

  Future<void> _onRefreshState(
    PlayerRefreshState event,
    Emitter<PlayerState> emit,
  ) async {
    await _fetchPlaybackState(emit);
  }

  Future<void> _onToggleLike(
    PlayerToggleLike event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.currentTrack == null) return;

    try {
      final trackId = state.currentTrack!.id;
      if (state.isLiked) {
        await _apiService.removeSavedTracks([trackId]);
        emit(state.copyWith(isLiked: false));
      } else {
        await _apiService.saveTracks([trackId]);
        emit(state.copyWith(isLiked: true));
      }
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to update like status: ${e.toString()}',
      ));
    }
  }

  Future<void> _fetchPlaybackState(Emitter<PlayerState> emit) async {
    try {
      final playback = await _apiService.getPlaybackState();

      if (playback == null) {
        emit(state.copyWith(
          isPlaying: false,
          isLoading: false,
          clearTrack: true,
        ));
        return;
      }

      final item = playback['item'] as Map<String, dynamic>?;
      Track? track;
      if (item != null) {
        track = Track.fromJson(item);
      }

      final device = playback['device'] as Map<String, dynamic>?;

      emit(state.copyWith(
        currentTrack: track,
        isPlaying: playback['is_playing'] as bool? ?? false,
        isShuffled: playback['shuffle_state'] as bool? ?? false,
        repeatMode: _parseRepeatMode(playback['repeat_state'] as String?),
        positionMs: playback['progress_ms'] as int? ?? 0,
        durationMs: track?.durationMs ?? 0,
        deviceId: device?['id'] as String?,
        deviceName: device?['name'] as String?,
        volume: device?['volume_percent'] as int? ?? 100,
        isLoading: false,
      ));

      // Check if current track is liked
      if (track != null) {
        _checkTrackLikeStatus(track.id);
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to get playback state: ${e.toString()}',
      ));
    }
  }

  RepeatMode _parseRepeatMode(String? mode) {
    switch (mode) {
      case 'track':
        return RepeatMode.track;
      case 'context':
        return RepeatMode.context;
      default:
        return RepeatMode.off;
    }
  }

  Future<void> _checkTrackLikeStatus(String trackId) async {
    try {
      final results = await _apiService.checkSavedTracks([trackId]);
      if (results.isNotEmpty) {
        // ignore: invalid_use_of_visible_for_testing_member
        emit(state.copyWith(isLiked: results.first));
      }
    } catch (_) {
      // Ignore errors for like status check
    }
  }

  @override
  Future<void> close() {
    _positionTimer?.cancel();
    return super.close();
  }
}

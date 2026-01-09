import 'package:equatable/equatable.dart';
import '../../../../core/models/track_model.dart';

/// Events for the player BLoC.
abstract class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

/// Request to play a track.
class PlayerPlayTrack extends PlayerEvent {
  const PlayerPlayTrack({
    required this.track,
    this.contextUri,
    this.tracks,
  });

  final Track track;
  final String? contextUri;
  final List<Track>? tracks;

  @override
  List<Object?> get props => [track, contextUri, tracks];
}

/// Request to play from a URI (playlist, album, etc).
class PlayerPlayContext extends PlayerEvent {
  const PlayerPlayContext({
    required this.contextUri,
    this.offsetPosition,
  });

  final String contextUri;
  final int? offsetPosition;

  @override
  List<Object?> get props => [contextUri, offsetPosition];
}

/// Request to pause playback.
class PlayerPause extends PlayerEvent {
  const PlayerPause();
}

/// Request to resume playback.
class PlayerResume extends PlayerEvent {
  const PlayerResume();
}

/// Request to skip to next track.
class PlayerSkipNext extends PlayerEvent {
  const PlayerSkipNext();
}

/// Request to skip to previous track.
class PlayerSkipPrevious extends PlayerEvent {
  const PlayerSkipPrevious();
}

/// Request to seek to a position.
class PlayerSeekTo extends PlayerEvent {
  const PlayerSeekTo({required this.positionMs});

  final int positionMs;

  @override
  List<Object?> get props => [positionMs];
}

/// Request to toggle shuffle.
class PlayerToggleShuffle extends PlayerEvent {
  const PlayerToggleShuffle();
}

/// Request to cycle repeat mode.
class PlayerCycleRepeat extends PlayerEvent {
  const PlayerCycleRepeat();
}

/// Request to refresh playback state.
class PlayerRefreshState extends PlayerEvent {
  const PlayerRefreshState();
}

/// Request to toggle like status for current track.
class PlayerToggleLike extends PlayerEvent {
  const PlayerToggleLike();
}

/// Request to add track to queue.
class PlayerAddToQueue extends PlayerEvent {
  const PlayerAddToQueue({required this.track});

  final Track track;

  @override
  List<Object?> get props => [track];
}

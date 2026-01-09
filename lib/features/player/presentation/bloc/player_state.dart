import 'package:equatable/equatable.dart';
import '../../../../core/models/track_model.dart';

/// Repeat modes for playback.
enum RepeatMode { off, context, track }

/// State for the player BLoC.
class PlayerState extends Equatable {
  const PlayerState({
    this.currentTrack,
    this.isPlaying = false,
    this.isShuffled = false,
    this.repeatMode = RepeatMode.off,
    this.positionMs = 0,
    this.durationMs = 0,
    this.isLiked = false,
    this.queue = const [],
    this.deviceId,
    this.deviceName,
    this.volume = 100,
    this.isLoading = false,
    this.errorMessage,
  });

  final Track? currentTrack;
  final bool isPlaying;
  final bool isShuffled;
  final RepeatMode repeatMode;
  final int positionMs;
  final int durationMs;
  final bool isLiked;
  final List<Track> queue;
  final String? deviceId;
  final String? deviceName;
  final int volume;
  final bool isLoading;
  final String? errorMessage;

  /// Whether there is an active playback.
  bool get hasActivePlayback => currentTrack != null;

  /// Progress as a percentage (0.0 - 1.0).
  double get progress {
    if (durationMs == 0) return 0.0;
    return positionMs / durationMs;
  }

  /// Formatted position string (mm:ss).
  String get positionFormatted {
    final minutes = (positionMs ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((positionMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Formatted duration string (mm:ss).
  String get durationFormatted {
    final minutes = (durationMs ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((durationMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  PlayerState copyWith({
    Track? currentTrack,
    bool? isPlaying,
    bool? isShuffled,
    RepeatMode? repeatMode,
    int? positionMs,
    int? durationMs,
    bool? isLiked,
    List<Track>? queue,
    String? deviceId,
    String? deviceName,
    int? volume,
    bool? isLoading,
    String? errorMessage,
    bool clearTrack = false,
    bool clearError = false,
    bool clearDevice = false,
  }) {
    return PlayerState(
      currentTrack: clearTrack ? null : (currentTrack ?? this.currentTrack),
      isPlaying: isPlaying ?? this.isPlaying,
      isShuffled: isShuffled ?? this.isShuffled,
      repeatMode: repeatMode ?? this.repeatMode,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      isLiked: isLiked ?? this.isLiked,
      queue: queue ?? this.queue,
      deviceId: clearDevice ? null : (deviceId ?? this.deviceId),
      deviceName: clearDevice ? null : (deviceName ?? this.deviceName),
      volume: volume ?? this.volume,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        currentTrack,
        isPlaying,
        isShuffled,
        repeatMode,
        positionMs,
        durationMs,
        isLiked,
        queue,
        deviceId,
        deviceName,
        volume,
        isLoading,
        errorMessage,
      ];
}

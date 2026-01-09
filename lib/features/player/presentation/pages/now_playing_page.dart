import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/models/track_model.dart';
import '../bloc/player_bloc.dart';
import '../bloc/player_event.dart';
import '../bloc/player_state.dart';

/// Full-screen now playing page.
class NowPlayingPage extends StatelessWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, state) {
        if (!state.hasActivePlayback) {
          return const Scaffold(
            body: Center(
              child: Text('No track playing'),
            ),
          );
        }

        final track = state.currentTrack!;

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Blurred background
              if (track.imageUrl != null)
                CachedNetworkImage(
                  imageUrl: track.imageUrl!,
                  fit: BoxFit.cover,
                ),
              // Dark overlay with blur
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.6),
                ),
              ),
              // Content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingLg,
                  ),
                  child: Column(
                    children: [
                      // Header
                      _Header(deviceName: state.deviceName, track: track),
                      const Spacer(),
                      // Album art
                      _AlbumArt(imageUrl: track.imageUrl)
                          .animate()
                          .fadeIn(duration: AppTheme.normalAnimation)
                          .scale(
                            begin: const Offset(0.9, 0.9),
                            end: const Offset(1, 1),
                            duration: AppTheme.normalAnimation,
                          ),
                      const SizedBox(height: AppTheme.spacingXl),
                      // Track info
                      _TrackInfo(
                        name: track.name,
                        artist: track.artistName,
                        isLiked: state.isLiked,
                      ),
                      const SizedBox(height: AppTheme.spacingLg),
                      // Progress bar
                      _ProgressBar(
                        progress: state.progress,
                        position: state.positionFormatted,
                        duration: state.durationFormatted,
                        positionMs: state.positionMs,
                        durationMs: state.durationMs,
                      ),
                      const SizedBox(height: AppTheme.spacingLg),
                      // Controls
                      _PlaybackControls(
                        isPlaying: state.isPlaying,
                        isShuffled: state.isShuffled,
                        repeatMode: state.repeatMode,
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.deviceName, required this.track});

  final String? deviceName;
  final Track track;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.textOnDark,
              size: 32,
            ),
          ),
          if (deviceName != null)
            Column(
              children: [
                Text(
                  'PLAYING ON',
                  style: AppTheme.labelSmall.copyWith(
                    color: AppColors.textOnDarkSecondary,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  deviceName!,
                  style: AppTheme.labelMedium.copyWith(
                    color: AppColors.textOnDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )
          else
            const SizedBox.shrink(),
          IconButton(
            onPressed: () => _showMoreOptions(context),
            icon: const Icon(
              Icons.more_vert,
              color: AppColors.textOnDark,
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _MoreOptionsSheet(track: track),
    );
  }
}

class _AlbumArt extends StatelessWidget {
  const _AlbumArt({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width - AppTheme.spacingLg * 2;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: imageUrl != null
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
              )
            : Container(
                color: AppColors.surfaceDark,
                child: const Icon(
                  Icons.music_note,
                  color: AppColors.textOnDarkSecondary,
                  size: 100,
                ),
              ),
      ),
    );
  }
}

class _TrackInfo extends StatelessWidget {
  const _TrackInfo({
    required this.name,
    required this.artist,
    required this.isLiked,
  });

  final String name;
  final String artist;
  final bool isLiked;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.headingSmall.copyWith(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodyLarge.copyWith(
                  color: AppColors.textOnDarkSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            context.read<PlayerBloc>().add(const PlayerToggleLike());
          },
          icon: Icon(
            isLiked ? Icons.favorite : Icons.favorite_border,
            color: isLiked ? AppColors.primary : AppColors.textOnDark,
            size: 28,
          ),
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.progress,
    required this.position,
    required this.duration,
    required this.positionMs,
    required this.durationMs,
  });

  final double progress;
  final String position;
  final String duration;
  final int positionMs;
  final int durationMs;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            activeTrackColor: AppColors.textOnDark,
            inactiveTrackColor: AppColors.textOnDarkSecondary.withValues(alpha: 0.3),
            thumbColor: AppColors.textOnDark,
            overlayColor: AppColors.textOnDark.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (value) {
              final newPosition = (value * durationMs).toInt();
              context.read<PlayerBloc>().add(PlayerSeekTo(positionMs: newPosition));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                position,
                style: AppTheme.labelSmall.copyWith(
                  color: AppColors.textOnDarkSecondary,
                ),
              ),
              Text(
                duration,
                style: AppTheme.labelSmall.copyWith(
                  color: AppColors.textOnDarkSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlaybackControls extends StatelessWidget {
  const _PlaybackControls({
    required this.isPlaying,
    required this.isShuffled,
    required this.repeatMode,
  });

  final bool isPlaying;
  final bool isShuffled;
  final RepeatMode repeatMode;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Shuffle
        IconButton(
          onPressed: () {
            context.read<PlayerBloc>().add(const PlayerToggleShuffle());
          },
          icon: Icon(
            Icons.shuffle_rounded,
            color: isShuffled ? AppColors.primary : AppColors.textOnDark,
            size: 24,
          ),
        ),
        // Previous
        IconButton(
          onPressed: () {
            context.read<PlayerBloc>().add(const PlayerSkipPrevious());
          },
          icon: const Icon(
            Icons.skip_previous_rounded,
            color: AppColors.textOnDark,
            size: 36,
          ),
        ),
        // Play/Pause
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.textOnDark,
          ),
          child: IconButton(
            onPressed: () {
              final bloc = context.read<PlayerBloc>();
              if (isPlaying) {
                bloc.add(const PlayerPause());
              } else {
                bloc.add(const PlayerResume());
              }
            },
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: AppColors.backgroundDark,
              size: 40,
            ),
          ),
        ),
        // Next
        IconButton(
          onPressed: () {
            context.read<PlayerBloc>().add(const PlayerSkipNext());
          },
          icon: const Icon(
            Icons.skip_next_rounded,
            color: AppColors.textOnDark,
            size: 36,
          ),
        ),
        // Repeat
        IconButton(
          onPressed: () {
            context.read<PlayerBloc>().add(const PlayerCycleRepeat());
          },
          icon: Icon(
            repeatMode == RepeatMode.track
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            color: repeatMode != RepeatMode.off
                ? AppColors.primary
                : AppColors.textOnDark,
            size: 24,
          ),
        ),
      ],
    );
  }
}

class _MoreOptionsSheet extends StatelessWidget {
  const _MoreOptionsSheet({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Track info header
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Row(
              children: [
                // Album art
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    color: AppColors.backgroundDark,
                    image: track.imageUrl != null
                        ? DecorationImage(
                            image: CachedNetworkImageProvider(track.imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: track.imageUrl == null
                      ? const Icon(
                          Icons.music_note,
                          color: AppColors.textOnDarkSecondary,
                        )
                      : null,
                ),
                const SizedBox(width: AppTheme.spacingSm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.titleSmall.copyWith(
                          color: AppColors.textOnDark,
                        ),
                      ),
                      Text(
                        track.artistName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodySmall.copyWith(
                          color: AppColors.textOnDarkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.dividerDark, height: 1),
          // Options
          _OptionTile(
            icon: Icons.playlist_add,
            label: 'Add to playlist',
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add to playlist coming soon')),
              );
            },
          ),
          if (track.artists.isNotEmpty)
            _OptionTile(
              icon: Icons.person,
              label: 'Go to artist',
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pop(); // Close now playing
                context.push('/artist/${track.artists.first.id}');
              },
            ),
          _OptionTile(
            icon: Icons.album,
            label: 'Go to album',
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pop(); // Close now playing
              context.push('/album/${track.album.id}');
            },
          ),
          _OptionTile(
            icon: Icons.share,
            label: 'Share',
            onTap: () {
              Navigator.pop(context);
              _shareTrack();
            },
          ),
          const SizedBox(height: AppTheme.spacingMd),
        ],
      ),
    );
  }

  void _shareTrack() {
    final spotifyUrl = 'https://open.spotify.com/track/${track.id}';
    Share.share(
      'Check out "${track.name}" by ${track.artistName} on Spotify!\n$spotifyUrl',
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textOnDark),
      title: Text(
        label,
        style: AppTheme.bodyLarge.copyWith(color: AppColors.textOnDark),
      ),
      onTap: onTap,
    );
  }
}

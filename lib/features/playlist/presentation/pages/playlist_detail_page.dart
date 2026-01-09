import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../home/presentation/widgets/track_list_tile.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/bloc/player_event.dart';
import '../../data/datasources/playlist_remote_datasource.dart';

/// Playlist detail page showing playlist info and tracks.
class PlaylistDetailPage extends StatefulWidget {
  const PlaylistDetailPage({
    super.key,
    required this.playlistId,
    required this.apiService,
  });

  final String playlistId;
  final SpotifyApiService apiService;

  @override
  State<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends State<PlaylistDetailPage> {
  late final PlaylistRemoteDataSourceImpl _dataSource;

  Playlist? _playlist;
  List<Track> _tracks = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _dataSource = PlaylistRemoteDataSourceImpl(apiService: widget.apiService);
    _loadPlaylistData();
  }

  Future<void> _loadPlaylistData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final playlist = await _dataSource.getPlaylist(widget.playlistId);
      final tracks = await _dataSource.getPlaylistTracks(widget.playlistId);

      if (mounted) {
        setState(() {
          _playlist = playlist;
          _tracks = tracks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load playlist: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const _LoadingView()
          : _error != null
              ? _ErrorView(message: _error!, onRetry: _loadPlaylistData)
              : _PlaylistContent(
                  playlist: _playlist!,
                  tracks: _tracks,
                  onPlayAll: _playAll,
                  onShuffle: _shufflePlay,
                  onTrackTap: _playTrack,
                ),
    );
  }

  void _playAll() {
    if (_tracks.isEmpty) return;
    context.read<PlayerBloc>().add(PlayerPlayContext(
          contextUri: 'spotify:playlist:${widget.playlistId}',
        ));
  }

  void _shufflePlay() {
    if (_tracks.isEmpty) return;
    // Enable shuffle first, then play
    context.read<PlayerBloc>().add(const PlayerToggleShuffle());
    context.read<PlayerBloc>().add(PlayerPlayContext(
          contextUri: 'spotify:playlist:${widget.playlistId}',
        ));
  }

  void _playTrack(Track track, int index) {
    context.read<PlayerBloc>().add(PlayerPlayContext(
          contextUri: 'spotify:playlist:${widget.playlistId}',
          offsetPosition: index,
        ));
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(color: AppColors.backgroundDark),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Column(
              children: List.generate(
                8,
                (index) => const Padding(
                  padding: EdgeInsets.only(bottom: AppTheme.spacingSm),
                  child: ShimmerHorizontalCard(height: 64),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.textOnDarkSecondary,
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium.copyWith(
                color: AppColors.textOnDarkSecondary,
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            TextButton(
              onPressed: onRetry,
              child: Text(
                'Retry',
                style: AppTheme.titleSmall.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistContent extends StatelessWidget {
  const _PlaylistContent({
    required this.playlist,
    required this.tracks,
    required this.onPlayAll,
    required this.onShuffle,
    required this.onTrackTap,
  });

  final Playlist playlist;
  final List<Track> tracks;
  final VoidCallback onPlayAll;
  final VoidCallback onShuffle;
  final void Function(Track track, int index) onTrackTap;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Header
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: AppColors.backgroundDark,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: _PlaylistHeader(playlist: playlist),
          ),
        ),
        // Playlist info and actions
        SliverToBoxAdapter(
          child: _PlaylistInfo(
            playlist: playlist,
            trackCount: tracks.length,
            onPlayAll: onPlayAll,
            onShuffle: onShuffle,
          ),
        ),
        // Track list
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final track = tracks[index];
              return TrackListTile(
                track: track,
                onTap: () => onTrackTap(track, index),
              )
                  .animate()
                  .fadeIn(
                    delay: Duration(milliseconds: 30 * index),
                    duration: AppTheme.quickAnimation,
                  )
                  .slideX(begin: 0.05, end: 0);
            },
            childCount: tracks.length,
          ),
        ),
        // Bottom padding
        const SliverToBoxAdapter(
          child: SizedBox(height: 100),
        ),
      ],
    );
  }
}

class _PlaylistHeader extends StatelessWidget {
  const _PlaylistHeader({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.8),
            AppColors.backgroundDark,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Playlist image
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  image: playlist.imageUrl != null
                      ? DecorationImage(
                          image: CachedNetworkImageProvider(playlist.imageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                  color: playlist.imageUrl == null ? AppColors.surfaceDark : null,
                ),
                child: playlist.imageUrl == null
                    ? const Icon(
                        Icons.playlist_play,
                        size: 64,
                        color: AppColors.textOnDarkSecondary,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaylistInfo extends StatelessWidget {
  const _PlaylistInfo({
    required this.playlist,
    required this.trackCount,
    required this.onPlayAll,
    required this.onShuffle,
  });

  final Playlist playlist;
  final int trackCount;
  final VoidCallback onPlayAll;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Playlist name
          Text(
            playlist.name,
            style: AppTheme.headingMedium.copyWith(
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          // Description
          if (playlist.description != null && playlist.description!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spacingXs),
              child: Text(
                playlist.description!,
                style: AppTheme.bodySmall.copyWith(
                  color: AppColors.textOnDarkSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          // Owner
          Text(
            'By ${playlist.owner.displayName}',
            style: AppTheme.bodySmall.copyWith(
              color: AppColors.textOnDarkSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          // Track count
          Text(
            '$trackCount songs',
            style: AppTheme.bodySmall.copyWith(
              color: AppColors.textOnDarkSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          // Action buttons
          Row(
            children: [
              // Shuffle button
              OutlinedButton.icon(
                onPressed: onShuffle,
                icon: const Icon(Icons.shuffle, size: 20),
                label: const Text('Shuffle'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textOnDark,
                  side: const BorderSide(color: AppColors.textOnDarkSecondary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusRound),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              // Play button
              ElevatedButton.icon(
                onPressed: onPlayAll,
                icon: const Icon(Icons.play_arrow, size: 24),
                label: const Text('Play'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusRound),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/network/spotify_api_service.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/bloc/player_event.dart';
import '../../data/datasources/album_remote_datasource.dart';

/// Album detail page showing album info and tracks.
class AlbumDetailPage extends StatefulWidget {
  const AlbumDetailPage({
    super.key,
    required this.albumId,
    required this.apiService,
  });

  final String albumId;
  final SpotifyApiService apiService;

  @override
  State<AlbumDetailPage> createState() => _AlbumDetailPageState();
}

class _AlbumDetailPageState extends State<AlbumDetailPage> {
  late final AlbumRemoteDataSourceImpl _dataSource;

  Album? _album;
  List<Track> _tracks = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _dataSource = AlbumRemoteDataSourceImpl(apiService: widget.apiService);
    _loadAlbumData();
  }

  Future<void> _loadAlbumData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final album = await _dataSource.getAlbum(widget.albumId);
      final tracks = await _dataSource.getAlbumTracks(widget.albumId);

      if (mounted) {
        setState(() {
          _album = album;
          _tracks = tracks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load album: ${e.toString()}';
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
              ? _ErrorView(message: _error!, onRetry: _loadAlbumData)
              : _AlbumContent(
                  album: _album!,
                  tracks: _tracks,
                  onPlayAll: _playAll,
                  onShuffle: _shufflePlay,
                  onTrackTap: _playTrack,
                  onArtistTap: _goToArtist,
                ),
    );
  }

  void _playAll() {
    if (_tracks.isEmpty) return;
    context.read<PlayerBloc>().add(PlayerPlayContext(
          contextUri: 'spotify:album:${widget.albumId}',
        ));
  }

  void _shufflePlay() {
    if (_tracks.isEmpty) return;
    context.read<PlayerBloc>().add(const PlayerToggleShuffle());
    context.read<PlayerBloc>().add(PlayerPlayContext(
          contextUri: 'spotify:album:${widget.albumId}',
        ));
  }

  void _playTrack(Track track, int index) {
    context.read<PlayerBloc>().add(PlayerPlayContext(
          contextUri: 'spotify:album:${widget.albumId}',
          offsetPosition: index,
        ));
  }

  void _goToArtist(Artist artist) {
    context.push('/artist/${artist.id}');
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
                  child: ShimmerHorizontalCard(height: 56),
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

class _AlbumContent extends StatelessWidget {
  const _AlbumContent({
    required this.album,
    required this.tracks,
    required this.onPlayAll,
    required this.onShuffle,
    required this.onTrackTap,
    required this.onArtistTap,
  });

  final Album album;
  final List<Track> tracks;
  final VoidCallback onPlayAll;
  final VoidCallback onShuffle;
  final void Function(Track track, int index) onTrackTap;
  final void Function(Artist artist) onArtistTap;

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
            background: _AlbumHeader(album: album),
          ),
        ),
        // Album info and actions
        SliverToBoxAdapter(
          child: _AlbumInfo(
            album: album,
            trackCount: tracks.length,
            onPlayAll: onPlayAll,
            onShuffle: onShuffle,
            onArtistTap: onArtistTap,
          ),
        ),
        // Track list
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final track = tracks[index];
              return _AlbumTrackTile(
                track: track,
                trackNumber: index + 1,
                onTap: () => onTrackTap(track, index),
              )
                  .animate()
                  .fadeIn(
                    delay: Duration(milliseconds: 30 * index),
                    duration: AppTheme.quickAnimation,
                  );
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

class _AlbumHeader extends StatelessWidget {
  const _AlbumHeader({required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.accent.withValues(alpha: 0.8),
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
              // Album artwork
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
                  image: album.imageUrl != null
                      ? DecorationImage(
                          image: CachedNetworkImageProvider(album.imageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                  color: album.imageUrl == null ? AppColors.surfaceDark : null,
                ),
                child: album.imageUrl == null
                    ? const Icon(
                        Icons.album,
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

class _AlbumInfo extends StatelessWidget {
  const _AlbumInfo({
    required this.album,
    required this.trackCount,
    required this.onPlayAll,
    required this.onShuffle,
    required this.onArtistTap,
  });

  final Album album;
  final int trackCount;
  final VoidCallback onPlayAll;
  final VoidCallback onShuffle;
  final void Function(Artist artist) onArtistTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Album name
          Text(
            album.name,
            style: AppTheme.headingMedium.copyWith(
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          // Artists (tappable)
          Wrap(
            children: album.artists.map((artist) {
              return GestureDetector(
                onTap: () => onArtistTap(artist),
                child: Text(
                  '${artist.name}${album.artists.last != artist ? ', ' : ''}',
                  style: AppTheme.titleSmall.copyWith(
                    color: AppColors.textOnDark,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          // Album type and year
          Text(
            '${album.albumType} • ${album.releaseDate?.substring(0, 4) ?? ''} • $trackCount songs',
            style: AppTheme.bodySmall.copyWith(
              color: AppColors.textOnDarkSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          // Action buttons
          Row(
            children: [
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

class _AlbumTrackTile extends StatelessWidget {
  const _AlbumTrackTile({
    required this.track,
    required this.trackNumber,
    required this.onTap,
  });

  final Track track;
  final int trackNumber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 32,
        child: Center(
          child: Text(
            '$trackNumber',
            style: AppTheme.bodyMedium.copyWith(
              color: AppColors.textOnDarkSecondary,
            ),
          ),
        ),
      ),
      title: Text(
        track.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.titleSmall.copyWith(
          color: AppColors.textOnDark,
        ),
      ),
      subtitle: Text(
        track.artists.map((a) => a.name).join(', '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.bodySmall.copyWith(
          color: AppColors.textOnDarkSecondary,
        ),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.more_vert, color: AppColors.textOnDarkSecondary),
        onPressed: () {
          // TODO: Show more options
        },
      ),
    );
  }
}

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
import '../../../home/presentation/widgets/track_list_tile.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/bloc/player_event.dart';
import '../../data/datasources/artist_remote_datasource.dart';

/// Artist detail page showing artist info, top tracks, and albums.
class ArtistDetailPage extends StatefulWidget {
  const ArtistDetailPage({
    super.key,
    required this.artistId,
    required this.apiService,
  });

  final String artistId;
  final SpotifyApiService apiService;

  @override
  State<ArtistDetailPage> createState() => _ArtistDetailPageState();
}

class _ArtistDetailPageState extends State<ArtistDetailPage> {
  late final ArtistRemoteDataSourceImpl _dataSource;

  Artist? _artist;
  List<Track> _topTracks = [];
  List<Album> _albums = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _dataSource = ArtistRemoteDataSourceImpl(apiService: widget.apiService);
    _loadArtistData();
  }

  Future<void> _loadArtistData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final artist = await _dataSource.getArtist(widget.artistId);
      final topTracks = await _dataSource.getArtistTopTracks(widget.artistId);
      final albums = await _dataSource.getArtistAlbums(widget.artistId);

      if (mounted) {
        setState(() {
          _artist = artist;
          _topTracks = topTracks;
          _albums = albums;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load artist: ${e.toString()}';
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
              ? _ErrorView(message: _error!, onRetry: _loadArtistData)
              : _ArtistContent(
                  artist: _artist!,
                  topTracks: _topTracks,
                  albums: _albums,
                  onPlayTopTracks: _playTopTracks,
                  onTrackTap: _playTrack,
                  onAlbumTap: _goToAlbum,
                ),
    );
  }

  void _playTopTracks() {
    if (_topTracks.isEmpty) return;
    context.read<PlayerBloc>().add(PlayerPlayTrack(
          track: _topTracks.first,
          tracks: _topTracks,
        ));
  }

  void _playTrack(Track track) {
    context.read<PlayerBloc>().add(PlayerPlayTrack(
          track: track,
          tracks: _topTracks,
        ));
  }

  void _goToAlbum(Album album) {
    context.push('/album/${album.id}');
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerText(width: 200, height: 32),
                const SizedBox(height: AppTheme.spacingMd),
                const ShimmerText(width: 150, height: 20),
                const SizedBox(height: AppTheme.spacingLg),
                ...List.generate(
                  5,
                  (index) => const Padding(
                    padding: EdgeInsets.only(bottom: AppTheme.spacingSm),
                    child: ShimmerHorizontalCard(height: 64),
                  ),
                ),
              ],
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

class _ArtistContent extends StatelessWidget {
  const _ArtistContent({
    required this.artist,
    required this.topTracks,
    required this.albums,
    required this.onPlayTopTracks,
    required this.onTrackTap,
    required this.onAlbumTap,
  });

  final Artist artist;
  final List<Track> topTracks;
  final List<Album> albums;
  final VoidCallback onPlayTopTracks;
  final void Function(Track track) onTrackTap;
  final void Function(Album album) onAlbumTap;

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
            background: _ArtistHeader(artist: artist),
          ),
        ),
        // Artist info
        SliverToBoxAdapter(
          child: _ArtistInfo(
            artist: artist,
            onPlayTopTracks: onPlayTopTracks,
          ),
        ),
        // Top tracks section
        if (topTracks.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                AppTheme.spacingLg,
                AppTheme.spacingMd,
                AppTheme.spacingSm,
              ),
              child: Text(
                'Popular',
                style: AppTheme.titleLarge.copyWith(
                  color: AppColors.textOnDark,
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final track = topTracks[index];
                return TrackListTile(
                  track: track,
                  showIndex: index + 1,
                  onTap: () => onTrackTap(track),
                )
                    .animate()
                    .fadeIn(
                      delay: Duration(milliseconds: 30 * index),
                      duration: AppTheme.quickAnimation,
                    );
              },
              childCount: topTracks.length > 5 ? 5 : topTracks.length,
            ),
          ),
        ],
        // Albums section
        if (albums.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                AppTheme.spacingLg,
                AppTheme.spacingMd,
                AppTheme.spacingSm,
              ),
              child: Text(
                'Discography',
                style: AppTheme.titleLarge.copyWith(
                  color: AppColors.textOnDark,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                itemCount: albums.length,
                itemBuilder: (context, index) {
                  final album = albums[index];
                  return _AlbumCard(
                    album: album,
                    onTap: () => onAlbumTap(album),
                  )
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 50 * index),
                        duration: AppTheme.normalAnimation,
                      )
                      .slideX(begin: 0.1, end: 0);
                },
              ),
            ),
          ),
        ],
        // Bottom padding
        const SliverToBoxAdapter(
          child: SizedBox(height: 100),
        ),
      ],
    );
  }
}

class _ArtistHeader extends StatelessWidget {
  const _ArtistHeader({required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.accentBlue.withValues(alpha: 0.8),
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
              // Artist image
              CircleAvatar(
                radius: 80,
                backgroundColor: AppColors.surfaceDark,
                backgroundImage: artist.imageUrl != null
                    ? CachedNetworkImageProvider(artist.imageUrl!)
                    : null,
                child: artist.imageUrl == null
                    ? const Icon(
                        Icons.person,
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

class _ArtistInfo extends StatelessWidget {
  const _ArtistInfo({
    required this.artist,
    required this.onPlayTopTracks,
  });

  final Artist artist;
  final VoidCallback onPlayTopTracks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Artist name
          Text(
            artist.name,
            style: AppTheme.headingLarge.copyWith(
              color: AppColors.textOnDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacingXs),
          // Followers count
          if (artist.followers > 0)
            Text(
              '${_formatFollowers(artist.followers)} followers',
              style: AppTheme.bodyMedium.copyWith(
                color: AppColors.textOnDarkSecondary,
              ),
            ),
          const SizedBox(height: AppTheme.spacingMd),
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () {
                  // TODO: Follow/unfollow artist
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textOnDark,
                  side: const BorderSide(color: AppColors.textOnDarkSecondary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusRound),
                  ),
                ),
                child: const Text('Follow'),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              ElevatedButton.icon(
                onPressed: onPlayTopTracks,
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

  String _formatFollowers(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.album,
    required this.onTap,
  });

  final Album album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: AppTheme.spacingSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Album artwork
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                color: AppColors.surfaceDark,
                image: album.imageUrl != null
                    ? DecorationImage(
                        image: CachedNetworkImageProvider(album.imageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: album.imageUrl == null
                  ? const Icon(
                      Icons.album,
                      size: 48,
                      color: AppColors.textOnDarkSecondary,
                    )
                  : null,
            ),
            const SizedBox(height: AppTheme.spacingXs),
            // Album name
            Text(
              album.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.bodySmall.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
            // Album type and year
            Text(
              '${album.releaseDate?.substring(0, 4) ?? ''} • ${album.albumType}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.bodySmall.copyWith(
                color: AppColors.textOnDarkSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

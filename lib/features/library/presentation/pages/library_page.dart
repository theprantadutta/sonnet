import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';
import '../bloc/library_state.dart';

/// Library page showing saved content.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  @override
  void initState() {
    super.initState();
    // Load library data when page is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final libraryBloc = context.read<LibraryBloc?>();
      if (libraryBloc != null &&
          libraryBloc.state.status == LibraryStatus.initial) {
        libraryBloc.add(const LibraryLoadRequested());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<LibraryBloc?>()?.add(const LibraryRefreshRequested());
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.yourLibrary,
                        style: AppTheme.headingMedium.copyWith(
                          color: isDark
                              ? AppColors.textOnDark
                              : AppColors.textPrimary,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.search),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Filter chips
              SliverToBoxAdapter(
                child: BlocBuilder<LibraryBloc, LibraryState>(
                  buildWhen: (prev, curr) => prev.filter != curr.filter,
                  builder: (context, state) {
                    return SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingMd),
                        children: [
                          _FilterChip(
                            label: 'Playlists',
                            isSelected: state.filter == LibraryFilter.playlists,
                            onSelected: () {
                              context.read<LibraryBloc>().add(
                                  const LibraryFilterChanged(
                                      LibraryFilter.playlists));
                            },
                          ),
                          _FilterChip(
                            label: 'Artists',
                            isSelected: state.filter == LibraryFilter.artists,
                            onSelected: () {
                              context.read<LibraryBloc>().add(
                                  const LibraryFilterChanged(
                                      LibraryFilter.artists));
                            },
                          ),
                          _FilterChip(
                            label: 'Albums',
                            isSelected: state.filter == LibraryFilter.albums,
                            onSelected: () {
                              context.read<LibraryBloc>().add(
                                  const LibraryFilterChanged(
                                      LibraryFilter.albums));
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppTheme.spacingMd),
              ),
              // Content
              BlocBuilder<LibraryBloc, LibraryState>(
                builder: (context, state) {
                  if (state.status == LibraryStatus.loading) {
                    return const SliverToBoxAdapter(
                      child: _LoadingContent(),
                    );
                  }

                  if (state.status == LibraryStatus.error) {
                    return SliverToBoxAdapter(
                      child: _ErrorContent(message: state.errorMessage),
                    );
                  }

                  return _buildContent(context, state);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, LibraryState state) {
    switch (state.filter) {
      case LibraryFilter.playlists:
        return _PlaylistsContent(playlists: state.playlists);
      case LibraryFilter.artists:
        return _ArtistsContent(artists: state.followedArtists);
      case LibraryFilter.albums:
        return _AlbumsContent(albums: state.savedAlbums);
      case LibraryFilter.podcasts:
        return const SliverToBoxAdapter(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(AppTheme.spacingXl),
              child: Text('Podcasts coming soon'),
            ),
          ),
        );
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppTheme.spacingSm),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        backgroundColor: AppColors.surfaceDark,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textOnDarkSecondary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusRound),
        ),
        side: BorderSide.none,
      ),
    );
  }
}

class _LoadingContent extends StatelessWidget {
  const _LoadingContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        children: List.generate(
          5,
          (index) => const Padding(
            padding: EdgeInsets.only(bottom: AppTheme.spacingSm),
            child: ShimmerHorizontalCard(height: 64),
          ),
        ),
      ),
    );
  }
}

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: isDark
                  ? AppColors.textOnDarkSecondary
                  : AppColors.textSecondary,
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              message ?? 'An error occurred',
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textOnDarkSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistsContent extends StatelessWidget {
  const _PlaylistsContent({required this.playlists});

  final List<Playlist> playlists;

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          // First item is Liked Songs
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: AppTheme.spacingXs,
              ),
              child: _LibraryItem(
                title: AppStrings.likedSongs,
                subtitle: 'Playlist',
                icon: Icons.favorite,
                iconColor: AppColors.primary,
                gradientColors: AppColors.primaryGradient,
                onTap: () {
                  // Liked songs is a special playlist
                  context.push('/playlist/liked-songs');
                },
              )
                  .animate()
                  .fadeIn(duration: AppTheme.quickAnimation)
                  .slideX(begin: 0.1, end: 0),
            );
          }

          // Playlists
          final playlistIndex = index - 1;
          if (playlistIndex < playlists.length) {
            final playlist = playlists[playlistIndex];
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: AppTheme.spacingXs,
              ),
              child: _LibraryItem(
                title: playlist.name,
                subtitle: 'Playlist',
                imageUrl: playlist.imageUrl,
                onTap: () {
                  context.push('/playlist/${playlist.id}');
                },
              )
                  .animate()
                  .fadeIn(
                    delay: Duration(milliseconds: 30 * index),
                    duration: AppTheme.quickAnimation,
                  )
                  .slideX(begin: 0.1, end: 0),
            );
          }

          return null;
        },
        childCount: playlists.length + 1,
      ),
    );
  }
}

class _ArtistsContent extends StatelessWidget {
  const _ArtistsContent({required this.artists});

  final List<Artist> artists;

  @override
  Widget build(BuildContext context) {
    if (artists.isEmpty) {
      return SliverToBoxAdapter(
        child: _EmptyContent(message: 'No followed artists'),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final artist = artists[index];
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: AppTheme.spacingXs,
            ),
            child: _ArtistItem(
              artist: artist,
              onTap: () {
                context.push('/artist/${artist.id}');
              },
            )
                .animate()
                .fadeIn(
                  delay: Duration(milliseconds: 30 * index),
                  duration: AppTheme.quickAnimation,
                )
                .slideX(begin: 0.1, end: 0),
          );
        },
        childCount: artists.length,
      ),
    );
  }
}

class _AlbumsContent extends StatelessWidget {
  const _AlbumsContent({required this.albums});

  final List<Album> albums;

  @override
  Widget build(BuildContext context) {
    if (albums.isEmpty) {
      return SliverToBoxAdapter(
        child: _EmptyContent(message: 'No saved albums'),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final album = albums[index];
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd,
              vertical: AppTheme.spacingXs,
            ),
            child: _LibraryItem(
              title: album.name,
              subtitle: album.artists.map((a) => a.name).join(', '),
              imageUrl: album.imageUrl,
              onTap: () {
                context.push('/album/${album.id}');
              },
            )
                .animate()
                .fadeIn(
                  delay: Duration(milliseconds: 30 * index),
                  duration: AppTheme.quickAnimation,
                )
                .slideX(begin: 0.1, end: 0),
          );
        },
        childCount: albums.length,
      ),
    );
  }
}

class _EmptyContent extends StatelessWidget {
  const _EmptyContent({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXl),
        child: Text(
          message,
          style: AppTheme.bodyMedium.copyWith(
            color: isDark
                ? AppColors.textOnDarkSecondary
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _LibraryItem extends StatelessWidget {
  const _LibraryItem({
    required this.title,
    required this.subtitle,
    this.icon,
    this.iconColor,
    this.gradientColors,
    this.imageUrl,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData? icon;
  final Color? iconColor;
  final List<Color>? gradientColors;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: gradientColors != null
              ? LinearGradient(
                  colors: gradientColors!,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: gradientColors == null ? AppColors.surfaceDark : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          image: imageUrl != null
              ? DecorationImage(
                  image: CachedNetworkImageProvider(imageUrl!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: icon != null
            ? Icon(icon, color: iconColor ?? Colors.white)
            : imageUrl == null
                ? const Icon(Icons.music_note,
                    color: AppColors.textOnDarkSecondary)
                : null,
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.titleSmall.copyWith(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.bodySmall.copyWith(
          color: isDark ? AppColors.textOnDarkSecondary : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _ArtistItem extends StatelessWidget {
  const _ArtistItem({required this.artist, this.onTap});

  final Artist artist;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: CircleAvatar(
        radius: 28,
        backgroundColor: AppColors.surfaceDark,
        backgroundImage: artist.imageUrl != null
            ? CachedNetworkImageProvider(artist.imageUrl!)
            : null,
        child: artist.imageUrl == null
            ? const Icon(Icons.person, color: AppColors.textOnDarkSecondary)
            : null,
      ),
      title: Text(
        artist.name,
        style: AppTheme.titleSmall.copyWith(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        'Artist',
        style: AppTheme.bodySmall.copyWith(
          color: isDark ? AppColors.textOnDarkSecondary : AppColors.textSecondary,
        ),
      ),
    );
  }
}

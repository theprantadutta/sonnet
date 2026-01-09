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
import '../../../home/presentation/widgets/track_list_tile.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/bloc/player_event.dart';
import '../bloc/search_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';

/// Search page for discovering music.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Load categories when page is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final searchBloc = context.read<SearchBloc?>();
      searchBloc?.add(const SearchCategoriesRequested());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header with search bar
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.search,
                    style: AppTheme.headingMedium.copyWith(
                      color: isDark
                          ? AppColors.textOnDark
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  // Search bar
                  _SearchBar(
                    controller: _searchController,
                    focusNode: _focusNode,
                    onChanged: (query) {
                      context.read<SearchBloc>().add(SearchQueryChanged(query));
                    },
                    onSubmitted: (query) {
                      context.read<SearchBloc>().add(SearchSubmitted(query));
                    },
                    onClear: () {
                      _searchController.clear();
                      context.read<SearchBloc>().add(const SearchCleared());
                    },
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  if (state.showBrowse) {
                    return _BrowseView(
                      categories: state.categories,
                      isLoading: state.categoriesLoading,
                    );
                  }

                  if (state.isSearching) {
                    return const _LoadingView();
                  }

                  if (state.status == SearchStatus.error) {
                    return _ErrorView(message: state.errorMessage);
                  }

                  if (state.status == SearchStatus.loaded && !state.hasResults) {
                    return _EmptyView(query: state.query);
                  }

                  return _SearchResultsView(results: state.results);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: AppTheme.bodyMedium.copyWith(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: AppStrings.searchHint,
          hintStyle: AppTheme.bodyMedium.copyWith(
            color: isDark
                ? AppColors.textOnDarkSecondary
                : AppColors.textTertiary,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: isDark
                ? AppColors.textOnDarkSecondary
                : AppColors.textSecondary,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, child) {
              if (value.text.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                onPressed: onClear,
                icon: Icon(
                  Icons.close,
                  color: isDark
                      ? AppColors.textOnDarkSecondary
                      : AppColors.textSecondary,
                ),
              );
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingSm,
          ),
        ),
      ),
    );
  }
}

class _BrowseView extends StatelessWidget {
  const _BrowseView({
    required this.categories,
    required this.isLoading,
  });

  final List<Category> categories;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isLoading && categories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerText(width: 100, height: 24),
            const SizedBox(height: AppTheme.spacingMd),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.6,
              ),
              itemCount: 8,
              itemBuilder: (context, index) {
                return const ShimmerBox(width: double.infinity, height: 100);
              },
            ),
          ],
        ),
      );
    }

    // Use static categories if API ones are empty
    final displayCategories = categories.isNotEmpty ? categories : _staticCategories;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.browseAll,
            style: AppTheme.titleLarge.copyWith(
              color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.6,
            ),
            itemCount: displayCategories.length,
            itemBuilder: (context, index) {
              final category = displayCategories[index];
              return _CategoryCard(category: category, index: index)
                  .animate()
                  .fadeIn(
                    delay: Duration(milliseconds: 50 * index),
                    duration: AppTheme.normalAnimation,
                  )
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1, 1),
                    delay: Duration(milliseconds: 50 * index),
                    duration: AppTheme.normalAnimation,
                  );
            },
          ),
        ],
      ),
    );
  }

  static final List<Category> _staticCategories = [
    const Category(id: 'pop', name: 'Pop', icons: []),
    const Category(id: 'hiphop', name: 'Hip-Hop', icons: []),
    const Category(id: 'rock', name: 'Rock', icons: []),
    const Category(id: 'rnb', name: 'R&B', icons: []),
    const Category(id: 'electronic', name: 'Electronic', icons: []),
    const Category(id: 'jazz', name: 'Jazz', icons: []),
    const Category(id: 'classical', name: 'Classical', icons: []),
    const Category(id: 'indie', name: 'Indie', icons: []),
  ];
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.index,
  });

  final Category category;
  final int index;

  static const _colors = [
    AppColors.primary,
    AppColors.accent,
    AppColors.accentGreen,
    AppColors.accentOrange,
    AppColors.accentBlue,
    AppColors.primaryDark,
    AppColors.success,
    AppColors.warning,
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Search for this category/genre
        final searchBloc = context.read<SearchBloc?>();
        if (searchBloc != null) {
          searchBloc.add(SearchSubmitted(category.name));
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: _colors[index % _colors.length],
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          image: category.iconUrl != null
              ? DecorationImage(
                  image: CachedNetworkImageProvider(category.iconUrl!),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    _colors[index % _colors.length].withValues(alpha: 0.8),
                    BlendMode.srcOver,
                  ),
                )
              : null,
        ),
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Text(
          category.name,
          style: AppTheme.titleMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        children: List.generate(
          5,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
            child: ShimmerHorizontalCard(height: 64),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.message});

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

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.query});

  final String query;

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
              Icons.search_off,
              size: 64,
              color: isDark
                  ? AppColors.textOnDarkSecondary
                  : AppColors.textSecondary,
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              'No results found for "$query"',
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

class _SearchResultsView extends StatelessWidget {
  const _SearchResultsView({required this.results});

  final dynamic results;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: isDark
                ? AppColors.textOnDarkSecondary
                : AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(text: 'Songs'),
              Tab(text: 'Artists'),
              Tab(text: 'Albums'),
              Tab(text: 'Playlists'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _TracksTab(tracks: results.tracks),
                _ArtistsTab(artists: results.artists),
                _AlbumsTab(albums: results.albums),
                _PlaylistsTab(playlists: results.playlists),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TracksTab extends StatelessWidget {
  const _TracksTab({required this.tracks});

  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    if (tracks.isEmpty) {
      return const _EmptyTabView(message: 'No songs found');
    }

    return ListView.builder(
      itemCount: tracks.length,
      itemBuilder: (context, index) {
        final track = tracks[index];
        return TrackListTile(
          track: track,
          onTap: () {
            context.read<PlayerBloc>().add(PlayerPlayTrack(
                  track: track,
                  tracks: tracks,
                ));
          },
        ).animate().fadeIn(
              delay: Duration(milliseconds: 30 * index),
              duration: AppTheme.quickAnimation,
            );
      },
    );
  }
}

class _ArtistsTab extends StatelessWidget {
  const _ArtistsTab({required this.artists});

  final List<Artist> artists;

  @override
  Widget build(BuildContext context) {
    if (artists.isEmpty) {
      return const _EmptyTabView(message: 'No artists found');
    }

    return ListView.builder(
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artist = artists[index];
        return _ArtistListTile(artist: artist).animate().fadeIn(
              delay: Duration(milliseconds: 30 * index),
              duration: AppTheme.quickAnimation,
            );
      },
    );
  }
}

class _ArtistListTile extends StatelessWidget {
  const _ArtistListTile({required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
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
          color: isDark
              ? AppColors.textOnDarkSecondary
              : AppColors.textSecondary,
        ),
      ),
      onTap: () {
        context.push('/artist/${artist.id}');
      },
    );
  }
}

class _AlbumsTab extends StatelessWidget {
  const _AlbumsTab({required this.albums});

  final List<Album> albums;

  @override
  Widget build(BuildContext context) {
    if (albums.isEmpty) {
      return const _EmptyTabView(message: 'No albums found');
    }

    return ListView.builder(
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return _AlbumListTile(album: album).animate().fadeIn(
              delay: Duration(milliseconds: 30 * index),
              duration: AppTheme.quickAnimation,
            );
      },
    );
  }
}

class _AlbumListTile extends StatelessWidget {
  const _AlbumListTile({required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Container(
        width: 56,
        height: 56,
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
            ? const Icon(Icons.album, color: AppColors.textOnDarkSecondary)
            : null,
      ),
      title: Text(
        album.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.titleSmall.copyWith(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        album.artists.map((a) => a.name).join(', '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.bodySmall.copyWith(
          color: isDark
              ? AppColors.textOnDarkSecondary
              : AppColors.textSecondary,
        ),
      ),
      onTap: () {
        context.push('/album/${album.id}');
      },
    );
  }
}

class _PlaylistsTab extends StatelessWidget {
  const _PlaylistsTab({required this.playlists});

  final List<Playlist> playlists;

  @override
  Widget build(BuildContext context) {
    if (playlists.isEmpty) {
      return const _EmptyTabView(message: 'No playlists found');
    }

    return ListView.builder(
      itemCount: playlists.length,
      itemBuilder: (context, index) {
        final playlist = playlists[index];
        return _PlaylistListTile(playlist: playlist).animate().fadeIn(
              delay: Duration(milliseconds: 30 * index),
              duration: AppTheme.quickAnimation,
            );
      },
    );
  }
}

class _PlaylistListTile extends StatelessWidget {
  const _PlaylistListTile({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          color: AppColors.surfaceDark,
          image: playlist.imageUrl != null
              ? DecorationImage(
                  image: CachedNetworkImageProvider(playlist.imageUrl!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: playlist.imageUrl == null
            ? const Icon(Icons.playlist_play,
                color: AppColors.textOnDarkSecondary)
            : null,
      ),
      title: Text(
        playlist.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.titleSmall.copyWith(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        'By ${playlist.owner.displayName}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.bodySmall.copyWith(
          color: isDark
              ? AppColors.textOnDarkSecondary
              : AppColors.textSecondary,
        ),
      ),
      onTap: () {
        context.push('/playlist/${playlist.id}');
      },
    );
  }
}

class _EmptyTabView extends StatelessWidget {
  const _EmptyTabView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Text(
        message,
        style: AppTheme.bodyMedium.copyWith(
          color: isDark
              ? AppColors.textOnDarkSecondary
              : AppColors.textSecondary,
        ),
      ),
    );
  }
}

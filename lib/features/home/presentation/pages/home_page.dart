import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/bloc/player_event.dart';
import '../bloc/home_bloc.dart';
import '../widgets/greeting_header.dart';
import '../widgets/section_header.dart';
import '../widgets/horizontal_track_list.dart';
import '../widgets/playlist_grid.dart';

/// Home page showing personalized content.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Load home data when page is first shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeBloc = context.read<HomeBloc?>();
      if (homeBloc != null && homeBloc.state.status == HomeStatus.initial) {
        homeBloc.add(const HomeLoadRequested());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<HomeBloc?>()?.add(const HomeRefreshRequested());
            // Wait a bit for the refresh to complete
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, authState) {
                    return GreetingHeader(
                      userName: authState.user?.displayName,
                    );
                  },
                ),
              ),
              // Content
              BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) {
                  if (state.status == HomeStatus.loading &&
                      state.topTracks.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: _LoadingContent(),
                    );
                  }

                  if (state.status == HomeStatus.error &&
                      state.topTracks.isEmpty) {
                    return SliverToBoxAdapter(
                      child: _ErrorContent(
                        message: state.errorMessage,
                        onRetry: () {
                          context.read<HomeBloc>().add(const HomeLoadRequested());
                        },
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildListDelegate([
                      // User playlists grid
                      if (state.userPlaylists.isNotEmpty) ...[
                        const SizedBox(height: AppTheme.spacingSm),
                        PlaylistGrid(
                          playlists: state.userPlaylists.take(6).toList(),
                        ),
                      ],
                      // Recently played
                      if (state.recentlyPlayed.isNotEmpty) ...[
                        const SizedBox(height: AppTheme.spacingLg),
                        const SectionHeader(title: AppStrings.recentlyPlayed),
                        HorizontalTrackList(
                          tracks: state.recentlyPlayed,
                          onTrackTap: (track) {
                            context.read<PlayerBloc>().add(PlayerPlayTrack(
                              track: track,
                              tracks: state.recentlyPlayed,
                            ));
                          },
                        ),
                      ],
                      // Top tracks
                      if (state.topTracks.isNotEmpty) ...[
                        const SizedBox(height: AppTheme.spacingMd),
                        const SectionHeader(title: AppStrings.topTracks),
                        HorizontalTrackList(
                          tracks: state.topTracks,
                          onTrackTap: (track) {
                            context.read<PlayerBloc>().add(PlayerPlayTrack(
                              track: track,
                              tracks: state.topTracks,
                            ));
                          },
                        ),
                      ],
                      // Featured playlists
                      if (state.featuredPlaylists.isNotEmpty) ...[
                        const SizedBox(height: AppTheme.spacingMd),
                        const SectionHeader(title: AppStrings.madeForYou),
                        HorizontalPlaylistList(
                          playlists: state.featuredPlaylists,
                          onPlaylistTap: (playlist) {
                            context.push('/playlist/${playlist.id}');
                          },
                        ),
                      ],
                      // Empty state
                      if (state.topTracks.isEmpty &&
                          state.recentlyPlayed.isEmpty &&
                          state.featuredPlaylists.isEmpty &&
                          state.userPlaylists.isEmpty) ...[
                        const _EmptyContent(),
                      ],
                      // Bottom padding
                      const SizedBox(height: AppTheme.spacingXl),
                    ]),
                  );
                },
              ),
            ],
          ),
        ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Playlist grid shimmer
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3,
            ),
            itemCount: 6,
            itemBuilder: (context, index) {
              return const ShimmerHorizontalCard(height: 56);
            },
          ),
          const SizedBox(height: AppTheme.spacingLg),
          // Section shimmer
          const ShimmerText(width: 150, height: 20),
          const SizedBox(height: AppTheme.spacingMd),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (context, index) {
                return const Padding(
                  padding: EdgeInsets.only(right: AppTheme.spacingSm),
                  child: ShimmerArtworkCard(size: 140),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({
    this.message,
    this.onRetry,
  });

  final String? message;
  final VoidCallback? onRetry;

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
              message ?? AppStrings.errorGeneric,
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textOnDarkSecondary
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppTheme.spacingMd),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(
                  AppStrings.retry,
                  style: AppTheme.titleSmall.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyContent extends StatelessWidget {
  const _EmptyContent();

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
              Icons.music_note_outlined,
              size: 64,
              color: isDark
                  ? AppColors.textOnDarkSecondary
                  : AppColors.textSecondary,
            ),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              'Start listening on Spotify to see your personalized content here',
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

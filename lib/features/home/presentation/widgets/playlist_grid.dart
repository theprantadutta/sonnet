import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/widgets/shimmer_loading.dart';

/// Grid of playlist cards.
class PlaylistGrid extends StatelessWidget {
  const PlaylistGrid({
    super.key,
    required this.playlists,
    this.onPlaylistTap,
    this.crossAxisCount = 2,
    this.shrinkWrap = true,
  });

  final List<Playlist> playlists;
  final void Function(Playlist)? onPlaylistTap;
  final int crossAxisCount;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: AppTheme.spacingSm,
        crossAxisSpacing: AppTheme.spacingSm,
        childAspectRatio: 3,
      ),
      itemCount: playlists.length,
      itemBuilder: (context, index) {
        final playlist = playlists[index];
        return _PlaylistCard(
          playlist: playlist,
          onTap: () => onPlaylistTap?.call(playlist),
        )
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
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({
    required this.playlist,
    this.onTap,
  });

  final Playlist playlist;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        ),
        child: Row(
          children: [
            // Playlist image
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusSmall),
                  bottomLeft: Radius.circular(AppTheme.radiusSmall),
                ),
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusSmall),
                  bottomLeft: Radius.circular(AppTheme.radiusSmall),
                ),
                child: playlist.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: playlist.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const ShimmerBox(
                          width: 56,
                          height: 56,
                        ),
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.music_note,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(
                        Icons.music_note,
                        color: AppColors.primary,
                      ),
              ),
            ),
            const SizedBox(width: AppTheme.spacingSm),
            // Playlist name
            Expanded(
              child: Text(
                playlist.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.titleSmall.copyWith(
                  color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spacingSm),
          ],
        ),
      ),
    );
  }
}

/// Horizontal scrollable list of playlists.
class HorizontalPlaylistList extends StatelessWidget {
  const HorizontalPlaylistList({
    super.key,
    required this.playlists,
    this.onPlaylistTap,
    this.itemWidth = 150,
  });

  final List<Playlist> playlists;
  final void Function(Playlist)? onPlaylistTap;
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemWidth + 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
        itemCount: playlists.length,
        itemBuilder: (context, index) {
          final playlist = playlists[index];
          return _LargePlaylistCard(
            playlist: playlist,
            width: itemWidth,
            onTap: () => onPlaylistTap?.call(playlist),
          )
              .animate()
              .fadeIn(
                delay: Duration(milliseconds: 50 * index),
                duration: AppTheme.normalAnimation,
              )
              .slideX(
                begin: 0.1,
                end: 0,
                delay: Duration(milliseconds: 50 * index),
                duration: AppTheme.normalAnimation,
              );
        },
      ),
    );
  }
}

class _LargePlaylistCard extends StatelessWidget {
  const _LargePlaylistCard({
    required this.playlist,
    required this.width,
    this.onTap,
  });

  final Playlist playlist;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        margin: const EdgeInsets.only(right: AppTheme.spacingSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Playlist image
            Container(
              width: width,
              height: width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                color: AppColors.surfaceDark,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                child: playlist.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: playlist.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const ShimmerBox(
                          width: double.infinity,
                          height: double.infinity,
                        ),
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.playlist_play,
                          color: AppColors.textOnDarkSecondary,
                          size: 48,
                        ),
                      )
                    : const Icon(
                        Icons.playlist_play,
                        color: AppColors.textOnDarkSecondary,
                        size: 48,
                      ),
              ),
            ),
            const SizedBox(height: 8),
            // Playlist name
            Text(
              playlist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.titleSmall.copyWith(
                color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            // Description or owner
            Text(
              playlist.description?.isNotEmpty == true
                  ? playlist.description!
                  : 'By ${playlist.owner.displayName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.bodySmall.copyWith(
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

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/widgets/shimmer_loading.dart';

/// Horizontal scrollable list of tracks.
class HorizontalTrackList extends StatelessWidget {
  const HorizontalTrackList({
    super.key,
    required this.tracks,
    this.onTrackTap,
    this.itemWidth = 140,
  });

  final List<Track> tracks;
  final void Function(Track)? onTrackTap;
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemWidth + 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
        itemCount: tracks.length,
        itemBuilder: (context, index) {
          final track = tracks[index];
          return _TrackCard(
            track: track,
            width: itemWidth,
            onTap: () => onTrackTap?.call(track),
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

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.width,
    this.onTap,
  });

  final Track track;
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
            // Album art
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
                child: track.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: track.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const ShimmerBox(
                          width: double.infinity,
                          height: double.infinity,
                        ),
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.music_note,
                          color: AppColors.textOnDarkSecondary,
                          size: 48,
                        ),
                      )
                    : const Icon(
                        Icons.music_note,
                        color: AppColors.textOnDarkSecondary,
                        size: 48,
                      ),
              ),
            ),
            const SizedBox(height: 8),
            // Track name
            Text(
              track.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.titleSmall.copyWith(
                color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            // Artist name
            Text(
              track.artistName,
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

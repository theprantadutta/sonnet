import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/widgets/shimmer_loading.dart';

/// A list tile for displaying a track.
class TrackListTile extends StatelessWidget {
  const TrackListTile({
    super.key,
    required this.track,
    this.onTap,
    this.onMoreTap,
    this.isPlaying = false,
    this.showIndex,
    this.trailing,
  });

  final Track track;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;
  final bool isPlaying;
  final int? showIndex;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMd,
          vertical: AppTheme.spacingSm,
        ),
        child: Row(
          children: [
            // Index or album art
            if (showIndex != null) ...[
              SizedBox(
                width: 24,
                child: Text(
                  '$showIndex',
                  style: AppTheme.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.textOnDarkSecondary
                        : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
            ],
            // Album art
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                color: AppColors.surfaceDark,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                child: track.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: track.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const ShimmerBox(
                          width: 48,
                          height: 48,
                        ),
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.music_note,
                          color: AppColors.textOnDarkSecondary,
                        ),
                      )
                    : const Icon(
                        Icons.music_note,
                        color: AppColors.textOnDarkSecondary,
                      ),
              ),
            ),
            const SizedBox(width: AppTheme.spacingSm),
            // Track info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          track.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.titleSmall.copyWith(
                            color: isPlaying
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.textOnDark
                                    : AppColors.textPrimary),
                          ),
                        ),
                      ),
                      if (track.explicit)
                        Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.textOnDarkSecondary.withValues(alpha: 0.3)
                                : AppColors.textSecondary.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            'E',
                            style: AppTheme.labelSmall.copyWith(
                              fontSize: 8,
                              color: isDark
                                  ? AppColors.textOnDarkSecondary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.artistNames,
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
            // Duration and more
            if (trailing != null)
              trailing!
            else ...[
              Text(
                track.durationFormatted,
                style: AppTheme.bodySmall.copyWith(
                  color: isDark
                      ? AppColors.textOnDarkSecondary
                      : AppColors.textTertiary,
                ),
              ),
              if (onMoreTap != null)
                IconButton(
                  onPressed: onMoreTap,
                  icon: Icon(
                    Icons.more_vert,
                    size: 20,
                    color: isDark
                        ? AppColors.textOnDarkSecondary
                        : AppColors.textTertiary,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

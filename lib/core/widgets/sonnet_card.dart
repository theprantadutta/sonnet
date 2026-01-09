import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import 'shimmer_loading.dart';

/// A styled card widget for displaying content in the Sonnet app.
class SonnetCard extends StatefulWidget {
  const SonnetCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.borderRadius,
    this.elevation = 2,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final double elevation;
  final Color? color;

  @override
  State<SonnetCard> createState() => _SonnetCardState();
}

class _SonnetCardState extends State<SonnetCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        widget.color ?? (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);
    final effectiveBorderRadius =
        widget.borderRadius ?? BorderRadius.circular(AppTheme.radiusMedium);

    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: widget.onTap != null ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: widget.onTap != null ? () => setState(() => _isPressed = false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: AppTheme.quickAnimation,
        curve: Curves.easeOutCubic,
        child: Container(
        margin: widget.margin,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: effectiveBorderRadius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
              blurRadius: widget.elevation * 2,
              offset: Offset(0, widget.elevation),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: effectiveBorderRadius,
          child: Padding(
            padding: widget.padding ?? EdgeInsets.zero,
            child: widget.child,
          ),
        ),
      ),
      ),
    );
  }
}

/// A card for displaying album, playlist, or artist artwork.
class ArtworkCard extends StatelessWidget {
  const ArtworkCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    this.onTap,
    this.size = 150,
    this.isCircular = false,
    this.showPlayButton = false,
  });

  final String? imageUrl;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final double size;
  final bool isCircular;
  final bool showPlayButton;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark,
                    borderRadius: isCircular
                        ? null
                        : BorderRadius.circular(AppTheme.radiusMedium),
                    shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: isCircular
                        ? BorderRadius.circular(size / 2)
                        : BorderRadius.circular(AppTheme.radiusMedium),
                    child: imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                const ShimmerBox(width: double.infinity, height: double.infinity),
                            errorWidget: (context, url, error) => Container(
                              color: AppColors.surfaceDark,
                              child: Icon(
                                Icons.music_note,
                                color: AppColors.textOnDarkSecondary,
                                size: size * 0.4,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.surfaceDark,
                            child: Icon(
                              Icons.music_note,
                              color: AppColors.textOnDarkSecondary,
                              size: size * 0.4,
                            ),
                          ),
                  ),
                ),
                if (showPlayButton)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.titleSmall.copyWith(
                color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodySmall.copyWith(
                  color: isDark
                      ? AppColors.textOnDarkSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A horizontal card for displaying tracks or compact items.
class HorizontalCard extends StatelessWidget {
  const HorizontalCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.height = 64,
  });

  final String? imageUrl;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SonnetCard(
      onTap: onTap,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Container(
            width: height - 16,
            height: height - 16,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              color: AppColors.surfaceDark,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              child: imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          const ShimmerBox(width: double.infinity, height: double.infinity),
                      errorWidget: (context, url, error) => const Icon(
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.titleSmall.copyWith(
                    color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.textOnDarkSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

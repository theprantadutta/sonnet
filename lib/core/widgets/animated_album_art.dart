import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import 'shimmer_loading.dart';

/// An animated album art widget with scale and fade effects.
class AnimatedAlbumArt extends StatefulWidget {
  const AnimatedAlbumArt({
    super.key,
    required this.imageUrl,
    this.size = 300,
    this.borderRadius,
    this.onTap,
    this.isPlaying = false,
    this.showShadow = true,
    this.heroTag,
  });

  final String? imageUrl;
  final double size;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool isPlaying;
  final bool showShadow;
  final String? heroTag;

  @override
  State<AnimatedAlbumArt> createState() => _AnimatedAlbumArtState();
}

class _AnimatedAlbumArtState extends State<AnimatedAlbumArt>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.isPlaying) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AnimatedAlbumArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius =
        widget.borderRadius ?? BorderRadius.circular(AppTheme.radiusLarge);

    Widget albumArt = AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = widget.isPlaying
            ? 1.0 + (_pulseController.value * 0.02)
            : (_isPressed ? 0.95 : 1.0);
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          borderRadius: effectiveBorderRadius,
          boxShadow: widget.showShadow
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: widget.isPlaying ? 32 : 24,
                    spreadRadius: widget.isPlaying ? 2 : 0,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: effectiveBorderRadius,
          child: widget.imageUrl != null
              ? CachedNetworkImage(
                  imageUrl: widget.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => ShimmerBox(
                    width: widget.size,
                    height: widget.size,
                    borderRadius: effectiveBorderRadius,
                  ),
                  errorWidget: (context, url, error) => _buildPlaceholder(),
                )
              : _buildPlaceholder(),
        ),
      ),
    );

    if (widget.heroTag != null) {
      albumArt = Hero(
        tag: widget.heroTag!,
        child: albumArt,
      );
    }

    return GestureDetector(
      onTapDown: widget.onTap != null
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.onTap != null
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.onTap != null
          ? () => setState(() => _isPressed = false)
          : null,
      onTap: widget.onTap,
      child: albumArt,
    )
        .animate(target: _isPressed ? 1 : 0)
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(0.95, 0.95),
          duration: AppTheme.quickAnimation,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.surfaceDark,
      child: Icon(
        Icons.music_note,
        color: AppColors.textOnDarkSecondary,
        size: widget.size * 0.4,
      ),
    );
  }
}

/// A rotating disc animation for the now playing view.
class RotatingDisc extends StatefulWidget {
  const RotatingDisc({
    super.key,
    required this.imageUrl,
    this.size = 280,
    this.isPlaying = false,
  });

  final String? imageUrl;
  final double size;
  final bool isPlaying;

  @override
  State<RotatingDisc> createState() => _RotatingDiscState();
}

class _RotatingDiscState extends State<RotatingDisc>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    if (widget.isPlaying) {
      _rotationController.repeat();
    }
  }

  @override
  void didUpdateWidget(RotatingDisc oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _rotationController.repeat();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _rotationController.stop();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _rotationController,
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotationController.value * 2 * 3.14159,
          child: child,
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer ring
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.grey.shade800,
                    Colors.grey.shade900,
                  ],
                ),
              ),
            ),
            // Album art
            Container(
              width: widget.size * 0.65,
              height: widget.size * 0.65,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: widget.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: widget.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.surfaceDark,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.surfaceDark,
                          child: const Icon(
                            Icons.music_note,
                            color: AppColors.textOnDarkSecondary,
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.surfaceDark,
                        child: const Icon(
                          Icons.music_note,
                          color: AppColors.textOnDarkSecondary,
                        ),
                      ),
              ),
            ),
            // Center hole
            Container(
              width: widget.size * 0.1,
              height: widget.size * 0.1,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.backgroundDark,
                border: Border.all(
                  color: Colors.grey.shade700,
                  width: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

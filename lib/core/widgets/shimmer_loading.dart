import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';

/// A shimmer loading placeholder.
class ShimmerLoading extends StatelessWidget {
  const ShimmerLoading({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: baseColor ??
          (isDark ? AppColors.shimmerBase : Colors.grey.shade300),
      highlightColor: highlightColor ??
          (isDark ? AppColors.shimmerHighlight : Colors.grey.shade100),
      child: child,
    );
  }
}

/// A shimmer box placeholder for loading states.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.isCircular = false,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool isCircular;

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              isCircular ? null : borderRadius ?? BorderRadius.circular(AppTheme.radiusMedium),
          shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        ),
      ),
    );
  }
}

/// A shimmer placeholder for text.
class ShimmerText extends StatelessWidget {
  const ShimmerText({
    super.key,
    required this.width,
    this.height = 16,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ShimmerBox(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
    );
  }
}

/// A shimmer placeholder for track list items.
class ShimmerTrackTile extends StatelessWidget {
  const ShimmerTrackTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingSm,
      ),
      child: Row(
        children: [
          const ShimmerBox(width: 48, height: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerText(width: MediaQuery.of(context).size.width * 0.5),
                const SizedBox(height: 4),
                ShimmerText(width: MediaQuery.of(context).size.width * 0.3, height: 12),
              ],
            ),
          ),
          const ShimmerBox(width: 32, height: 16),
        ],
      ),
    );
  }
}

/// A shimmer placeholder for artwork cards.
class ShimmerArtworkCard extends StatelessWidget {
  const ShimmerArtworkCard({
    super.key,
    this.size = 150,
    this.isCircular = false,
  });

  final double size;
  final bool isCircular;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ShimmerBox(
            width: size,
            height: size,
            isCircular: isCircular,
          ),
          const SizedBox(height: 8),
          ShimmerText(width: size * 0.8),
          const SizedBox(height: 4),
          ShimmerText(width: size * 0.5, height: 12),
        ],
      ),
    );
  }
}

/// A shimmer placeholder for horizontal cards.
class ShimmerHorizontalCard extends StatelessWidget {
  const ShimmerHorizontalCard({
    super.key,
    this.height = 64,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          ShimmerBox(width: height - 16, height: height - 16),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShimmerText(width: MediaQuery.of(context).size.width * 0.4),
                const SizedBox(height: 4),
                ShimmerText(width: MediaQuery.of(context).size.width * 0.25, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

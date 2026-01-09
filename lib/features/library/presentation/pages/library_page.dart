import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_theme.dart';

/// Library page showing saved content.
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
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
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                  children: [
                    _FilterChip(label: 'Playlists', isSelected: true),
                    _FilterChip(label: 'Artists', isSelected: false),
                    _FilterChip(label: 'Albums', isSelected: false),
                    _FilterChip(label: 'Podcasts', isSelected: false),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppTheme.spacingMd),
            ),
            // Liked Songs card
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                child: _LibraryItem(
                  title: AppStrings.likedSongs,
                  subtitle: 'Playlist',
                  icon: Icons.favorite,
                  iconColor: AppColors.primary,
                  gradientColors: AppColors.primaryGradient,
                ),
              ),
            ),
            // Placeholder items
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingMd,
                      vertical: AppTheme.spacingXs,
                    ),
                    child: _LibraryItem(
                      title: 'Playlist ${index + 1}',
                      subtitle: 'Playlist',
                      showImage: true,
                    ),
                  );
                },
                childCount: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
  });

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppTheme.spacingSm),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) {},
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

class _LibraryItem extends StatelessWidget {
  const _LibraryItem({
    required this.title,
    required this.subtitle,
    this.icon,
    this.iconColor,
    this.gradientColors,
    this.showImage = false,
  });

  final String title;
  final String subtitle;
  final IconData? icon;
  final Color? iconColor;
  final List<Color>? gradientColors;
  final bool showImage;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      contentPadding: EdgeInsets.zero,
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
        ),
        child: icon != null
            ? Icon(icon, color: iconColor ?? Colors.white)
            : showImage
                ? const Icon(Icons.music_note, color: AppColors.textOnDarkSecondary)
                : null,
      ),
      title: Text(
        title,
        style: AppTheme.titleSmall.copyWith(
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.bodySmall.copyWith(
          color: isDark ? AppColors.textOnDarkSecondary : AppColors.textSecondary,
        ),
      ),
    );
  }
}

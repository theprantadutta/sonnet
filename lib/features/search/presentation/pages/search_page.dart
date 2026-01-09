import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_theme.dart';

/// Search page for discovering music.
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingMd,
                        vertical: AppTheme.spacingSm,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceDark
                            : AppColors.surfaceLight,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: isDark
                                ? AppColors.textOnDarkSecondary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppTheme.spacingSm),
                          Expanded(
                            child: Text(
                              AppStrings.searchHint,
                              style: AppTheme.bodyMedium.copyWith(
                                color: isDark
                                    ? AppColors.textOnDarkSecondary
                                    : AppColors.textTertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Browse categories
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacingMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.browseAll,
                      style: AppTheme.titleLarge.copyWith(
                        color: isDark
                            ? AppColors.textOnDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingMd),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.6,
                      ),
                      itemCount: 8,
                      itemBuilder: (context, index) {
                        final colors = [
                          AppColors.primary,
                          AppColors.accent,
                          AppColors.accentGreen,
                          AppColors.accentOrange,
                          AppColors.accentBlue,
                          AppColors.primaryDark,
                          AppColors.success,
                          AppColors.warning,
                        ];
                        final names = [
                          'Pop',
                          'Hip-Hop',
                          'Rock',
                          'R&B',
                          'Electronic',
                          'Jazz',
                          'Classical',
                          'Indie',
                        ];
                        return Container(
                          decoration: BoxDecoration(
                            color: colors[index % colors.length],
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMedium),
                          ),
                          padding: const EdgeInsets.all(AppTheme.spacingMd),
                          child: Text(
                            names[index % names.length],
                            style: AppTheme.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

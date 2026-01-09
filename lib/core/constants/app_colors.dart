import 'package:flutter/material.dart';

/// Sonnet app color palette.
///
/// Design philosophy: Premium, modern, and elegant with deep purples
/// and soft lavenders creating a refined music experience.
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF6B4EFF);
  static const Color primaryLight = Color(0xFF9D8AFF);
  static const Color primaryDark = Color(0xFF4B35B3);

  // Secondary Colors
  static const Color secondary = Color(0xFFE8E0FF);
  static const Color secondaryLight = Color(0xFFF5F2FF);
  static const Color secondaryDark = Color(0xFFD4C8FF);

  // Background Colors
  static const Color backgroundDark = Color(0xFF1A1A2E);
  static const Color backgroundDarker = Color(0xFF12121F);
  static const Color surfaceDark = Color(0xFF252542);

  // Light Mode
  static const Color backgroundLight = Color(0xFFF8F8FC);
  static const Color surfaceLight = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6E6E8A);
  static const Color textTertiary = Color(0xFF9E9EB8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkSecondary = Color(0xFFB8B8D0);

  // Accent Colors
  static const Color accent = Color(0xFFFF6B9D);
  static const Color accentGreen = Color(0xFF1DB954);
  static const Color accentOrange = Color(0xFFFF8C42);
  static const Color accentBlue = Color(0xFF4ECDC4);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF6B4EFF),
    Color(0xFF9D8AFF),
  ];

  static const List<Color> darkGradient = [
    Color(0xFF1A1A2E),
    Color(0xFF252542),
  ];

  static const List<Color> accentGradient = [
    Color(0xFFFF6B9D),
    Color(0xFFFF8C42),
  ];

  // Glass Effect Colors
  static const Color glassLight = Color(0x1AFFFFFF);
  static const Color glassDark = Color(0x1A000000);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Shimmer Colors
  static const Color shimmerBase = Color(0xFF2A2A4A);
  static const Color shimmerHighlight = Color(0xFF3A3A5A);

  // Divider
  static const Color divider = Color(0x1F000000);
  static const Color dividerDark = Color(0x1FFFFFFF);
}

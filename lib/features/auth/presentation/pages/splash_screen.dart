import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_theme.dart';
import '../bloc/auth_bloc.dart';

/// Splash screen displayed on app launch.
///
/// Shows animated logo and checks authentication status.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Check auth status after animation
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        context.read<AuthBloc>().add(const AuthCheckRequested());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.go('/home');
        } else if (state.status == AuthStatus.unauthenticated) {
          context.go('/onboarding');
        } else if (state.status == AuthStatus.error) {
          context.go('/login');
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              _buildLogo(),
              const SizedBox(height: 24),
              // App name
              _buildAppName(),
              const SizedBox(height: 8),
              // Tagline
              _buildTagline(),
              const SizedBox(height: 48),
              // Loading indicator
              _buildLoadingIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.primaryGradient,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4),
            blurRadius: 32,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Text(
          'S',
          style: AppTheme.headingLarge.copyWith(
            fontSize: 64,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    )
        .animate()
        .scale(
          begin: const Offset(0.5, 0.5),
          end: const Offset(1, 1),
          duration: AppTheme.slowAnimation,
          curve: Curves.elasticOut,
        )
        .fadeIn(duration: AppTheme.normalAnimation);
  }

  Widget _buildAppName() {
    return Text(
      AppStrings.appName,
      style: AppTheme.headingLarge.copyWith(
        color: Colors.white,
        letterSpacing: 2,
      ),
    )
        .animate()
        .fadeIn(
          delay: const Duration(milliseconds: 300),
          duration: AppTheme.normalAnimation,
        )
        .slideY(
          begin: 0.3,
          end: 0,
          duration: AppTheme.normalAnimation,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildTagline() {
    return Text(
      AppStrings.appTagline,
      style: AppTheme.bodyMedium.copyWith(
        color: AppColors.textOnDarkSecondary,
        letterSpacing: 1,
      ),
    )
        .animate()
        .fadeIn(
          delay: const Duration(milliseconds: 500),
          duration: AppTheme.normalAnimation,
        )
        .slideY(
          begin: 0.3,
          end: 0,
          duration: AppTheme.normalAnimation,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
      width: 32,
      height: 32,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          AppColors.primary.withValues(alpha: 0.8),
        ),
      ),
    )
        .animate()
        .fadeIn(
          delay: const Duration(milliseconds: 800),
          duration: AppTheme.normalAnimation,
        );
  }
}

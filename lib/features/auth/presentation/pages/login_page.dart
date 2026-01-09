import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_theme.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/spotify_login_button.dart';

/// Login page with Spotify OAuth button.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.go('/home');
        } else if (state.status == AuthStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? AppStrings.errorGeneric),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.backgroundDarker,
                AppColors.backgroundDark,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              child: Column(
                children: [
                  const Spacer(),
                  _buildHeader(),
                  const Spacer(),
                  _buildLoginSection(context),
                  const SizedBox(height: AppTheme.spacingXl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.primaryGradient,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'S',
              style: AppTheme.headingLarge.copyWith(
                fontSize: 48,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        )
            .animate()
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1, 1),
              duration: AppTheme.normalAnimation,
              curve: Curves.easeOutCubic,
            )
            .fadeIn(),
        const SizedBox(height: AppTheme.spacingLg),
        // App name
        Text(
          AppStrings.appName,
          style: AppTheme.headingLarge.copyWith(
            color: Colors.white,
            letterSpacing: 2,
          ),
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 200))
            .slideY(begin: 0.2, end: 0),
        const SizedBox(height: AppTheme.spacingSm),
        // Tagline
        Text(
          AppStrings.appTagline,
          style: AppTheme.bodyMedium.copyWith(
            color: AppColors.textOnDarkSecondary,
          ),
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 300))
            .slideY(begin: 0.2, end: 0),
      ],
    );
  }

  Widget _buildLoginSection(BuildContext context) {
    return Column(
      children: [
        // Welcome text
        Text(
          AppStrings.loginTitle,
          style: AppTheme.headingSmall.copyWith(
            color: Colors.white,
          ),
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 400))
            .slideY(begin: 0.2, end: 0),
        const SizedBox(height: AppTheme.spacingSm),
        Text(
          AppStrings.loginSubtitle,
          style: AppTheme.bodyMedium.copyWith(
            color: AppColors.textOnDarkSecondary,
          ),
          textAlign: TextAlign.center,
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 500))
            .slideY(begin: 0.2, end: 0),
        const SizedBox(height: AppTheme.spacingXl),
        // Spotify login button
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isLoading = state.status == AuthStatus.authenticating;
            return SpotifyLoginButton(
              onPressed: isLoading
                  ? null
                  : () {
                      context.read<AuthBloc>().add(const AuthLoginRequested());
                    },
              isLoading: isLoading,
            );
          },
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 600))
            .slideY(begin: 0.2, end: 0),
        const SizedBox(height: AppTheme.spacingMd),
        // Terms notice
        Text(
          'By continuing, you agree to our Terms of Service\nand Privacy Policy',
          style: AppTheme.bodySmall.copyWith(
            color: AppColors.textOnDarkSecondary.withValues(alpha: 0.7),
          ),
          textAlign: TextAlign.center,
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 700)),
      ],
    );
  }
}

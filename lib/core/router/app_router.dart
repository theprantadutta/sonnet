import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/splash_screen.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/library/presentation/pages/library_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/player/presentation/pages/now_playing_page.dart';
import '../../features/player/presentation/widgets/mini_player.dart';
import '../../features/playlist/presentation/pages/playlist_detail_page.dart';
import '../../features/album/presentation/pages/album_detail_page.dart';
import '../../features/artist/presentation/pages/artist_detail_page.dart';
import '../constants/app_theme.dart';
import '../network/spotify_api_service.dart';

/// App router configuration using go_router.
class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'shell');

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      // Splash screen
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // Onboarding
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      // Login
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      // Now playing (full screen modal)
      GoRoute(
        path: '/now-playing',
        name: 'now-playing',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const NowPlayingPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      // Playlist detail
      GoRoute(
        path: '/playlist/:id',
        name: 'playlist',
        builder: (context, state) {
          final playlistId = state.pathParameters['id'] ?? '';
          final apiService = context.read<SpotifyApiService>();
          return PlaylistDetailPage(
            playlistId: playlistId,
            apiService: apiService,
          );
        },
      ),
      // Album detail
      GoRoute(
        path: '/album/:id',
        name: 'album',
        builder: (context, state) {
          final albumId = state.pathParameters['id'] ?? '';
          final apiService = context.read<SpotifyApiService>();
          return AlbumDetailPage(
            albumId: albumId,
            apiService: apiService,
          );
        },
      ),
      // Artist detail
      GoRoute(
        path: '/artist/:id',
        name: 'artist',
        builder: (context, state) {
          final artistId = state.pathParameters['id'] ?? '';
          final apiService = context.read<SpotifyApiService>();
          return ArtistDetailPage(
            artistId: artistId,
            apiService: apiService,
          );
        },
      ),
      // Main shell with bottom navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) => _buildPageWithTransition(
              context,
              state,
              const HomePage(),
            ),
          ),
          GoRoute(
            path: '/search',
            name: 'search',
            pageBuilder: (context, state) => _buildPageWithTransition(
              context,
              state,
              const SearchPage(),
            ),
          ),
          GoRoute(
            path: '/library',
            name: 'library',
            pageBuilder: (context, state) => _buildPageWithTransition(
              context,
              state,
              const LibraryPage(),
            ),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            pageBuilder: (context, state) => _buildPageWithTransition(
              context,
              state,
              const ProfilePage(),
            ),
          ),
        ],
      ),
    ],
  );

  static CustomTransitionPage _buildPageWithTransition(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurveTween(curve: Curves.easeOutCubic).animate(animation),
          child: child,
        );
      },
      transitionDuration: AppTheme.normalAnimation,
    );
  }
}

/// Main shell with bottom navigation bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _routes = ['/home', '/search', '/library', '/profile'];

  void _onItemTapped(int index) {
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
      context.go(_routes[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Update current index based on location
    final location = GoRouterState.of(context).uri.path;
    final newIndex = _routes.indexOf(location);
    if (newIndex != -1 && newIndex != _currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _currentIndex = newIndex);
        }
      });
    }

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: widget.child),
          MiniPlayer(
            onTap: () => context.push('/now-playing'),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music_outlined),
            activeIcon: Icon(Icons.library_music),
            label: 'Library',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

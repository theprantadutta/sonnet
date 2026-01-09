import 'package:flutter/material.dart';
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
import '../constants/app_theme.dart';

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
      // Playlist detail (placeholder for Phase 9)
      GoRoute(
        path: '/playlist/:id',
        name: 'playlist',
        builder: (context, state) {
          final playlistId = state.pathParameters['id'];
          return _PlaylistPlaceholder(playlistId: playlistId);
        },
      ),
      // Album detail (placeholder for Phase 9)
      GoRoute(
        path: '/album/:id',
        name: 'album',
        builder: (context, state) {
          final albumId = state.pathParameters['id'];
          return _AlbumPlaceholder(albumId: albumId);
        },
      ),
      // Artist detail (placeholder for Phase 9)
      GoRoute(
        path: '/artist/:id',
        name: 'artist',
        builder: (context, state) {
          final artistId = state.pathParameters['id'];
          return _ArtistPlaceholder(artistId: artistId);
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

/// Placeholder for playlist detail page (Phase 9).
class _PlaylistPlaceholder extends StatelessWidget {
  const _PlaylistPlaceholder({this.playlistId});

  final String? playlistId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlist'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.playlist_play, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('Playlist: $playlistId'),
            const SizedBox(height: 8),
            const Text('Coming soon in Phase 9'),
          ],
        ),
      ),
    );
  }
}

/// Placeholder for album detail page (Phase 9).
class _AlbumPlaceholder extends StatelessWidget {
  const _AlbumPlaceholder({this.albumId});

  final String? albumId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Album'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.album, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('Album: $albumId'),
            const SizedBox(height: 8),
            const Text('Coming soon in Phase 9'),
          ],
        ),
      ),
    );
  }
}

/// Placeholder for artist detail page (Phase 9).
class _ArtistPlaceholder extends StatelessWidget {
  const _ArtistPlaceholder({this.artistId});

  final String? artistId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artist'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('Artist: $artistId'),
            const SizedBox(height: 8),
            const Text('Coming soon in Phase 9'),
          ],
        ),
      ),
    );
  }
}

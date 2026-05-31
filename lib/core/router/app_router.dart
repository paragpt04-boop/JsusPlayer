import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/splash_screen.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/live_tv_screen.dart';
import '../../presentation/screens/movies_screen.dart';
import '../../presentation/screens/all_screens.dart';
import '../../presentation/screens/player_screen.dart';
import '../../presentation/screens/add_source_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const liveTV = '/live';
  static const movies = '/movies';
  static const series = '/series';
  static const search = '/search';
  static const player = '/player';
  static const epg = '/epg';
  static const settings = '/settings';
  static const addSource = '/add-source';
  static const profiles = '/profiles';
  static const favorites = '/favorites';
  static const history = '/history';
  static const pin = '/pin';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashScreen()),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
          GoRoute(path: AppRoutes.liveTV, builder: (_, __) => const LiveTVScreen()),
          GoRoute(path: AppRoutes.movies, builder: (_, __) => const MoviesScreen()),
          GoRoute(path: AppRoutes.series, builder: (_, __) => const SeriesScreen()),
          GoRoute(path: AppRoutes.search, builder: (_, __) => const SearchScreen()),
          GoRoute(path: AppRoutes.favorites, builder: (_, __) => const FavoritesScreen()),
          GoRoute(path: AppRoutes.settings, builder: (_, __) => const SettingsScreen()),
        ],
      ),
      GoRoute(
        path: AppRoutes.player,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return PlayerScreen(
            streamUrl: extra['url'] as String,
            title: extra['title'] as String? ?? '',
            type: extra['type'] as String? ?? 'live',
            position: extra['position'] as Duration?,
          );
        },
      ),
      GoRoute(path: AppRoutes.addSource, builder: (context, state) {
        final tab = state.uri.queryParameters['tab'] ?? 'm3u';
        return AddSourceScreen(initialTab: tab);
      }),
      GoRoute(path: AppRoutes.profiles, builder: (_, __) => const ProfilesScreen()),
      GoRoute(path: AppRoutes.history, builder: (_, __) => const HistoryScreen()),
      GoRoute(path: AppRoutes.pin, builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return PinScreen(mode: extra?['mode'] as String? ?? 'verify');
      }),
    ],
  );
});

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;

  final _tabs = [
    (AppRoutes.home,     Icons.home_rounded,       'Inicio'),
    (AppRoutes.liveTV,   Icons.live_tv_rounded,    'En Vivo'),
    (AppRoutes.movies,   Icons.movie_rounded,      'Películas'),
    (AppRoutes.series,   Icons.tv_rounded,         'Series'),
    (AppRoutes.search,   Icons.search_rounded,     'Buscar'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E0D3E), Color(0xFF0D0620)],
          ),
          border: Border(top: BorderSide(color: Colors.purple.withOpacity(0.3), width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _idx,
          backgroundColor: Colors.transparent,
          selectedItemColor: const Color(0xFFE040FB),
          unselectedItemColor: const Color(0xFF7E57C2),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          onTap: (i) {
            setState(() => _idx = i);
            context.go(_tabs[i].$1);
          },
          items: _tabs.map((t) => BottomNavigationBarItem(
            icon: Icon(t.$2),
            label: t.$3,
          )).toList(),
        ),
      ),
    );
  }
}

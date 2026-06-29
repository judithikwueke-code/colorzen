import 'package:go_router/go_router.dart';

import '../features/coloring_engine/presentation/coloring_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/settings/presentation/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/coloring/:assetName',
      builder: (context, state) => ColoringScreen(
        assetBasePath: 'assets/artworks/${state.pathParameters['assetName']}',
      ),
    ),
  ],
);

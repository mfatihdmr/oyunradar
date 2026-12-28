import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'data/models/media_models.dart';
import 'state/list_target.dart';
import 'ui/screens/browse_screen.dart';
import 'ui/screens/explore_screen.dart';
import 'ui/screens/game_detail_screen.dart';
import 'ui/screens/game_list_screen.dart';
import 'ui/screens/gallery_screen.dart';
import 'ui/screens/library_screen.dart';
import 'ui/screens/reviews_screen.dart';
import 'ui/screens/search_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/shell_screen.dart';
import 'ui/screens/wrapped_screen.dart';

class GalleryArgs {
  const GalleryArgs({
    required this.urls,
    required this.index,
    required this.title,
    this.movies = const [],
    this.movie,
  });

  final List<String> urls;
  final int index;
  final String title;
  final List<RawgMovie> movies;

  /// When set, the gallery opens straight into this trailer's player instead
  /// of the screenshot pager (used by the trailer tiles on the detail page).
  final RawgMovie? movie;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/explore',
    debugLogDiagnostics: kDebugMode,
    routes: [
      StatefulShellRoute.indexedStack(
        builder:
            (context, state, navigationShell) =>
                AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (_, __) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (_, __) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/browse',
                builder: (_, __) => const BrowseScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (_, __) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, __) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/games',
        builder:
            (context, state) => GameListScreen(
              target: ListTarget.fromQueryParameters(state.uri.queryParameters),
            ),
      ),
      GoRoute(
        path: '/game/:idOrSlug',
        builder:
            (context, state) => GameDetailScreen(
              idOrSlug: state.pathParameters['idOrSlug'] ?? '',
            ),
        routes: [
          GoRoute(
            path: 'gallery',
            builder:
                (context, state) => GalleryScreen(
                  args: state.extra as GalleryArgs? ?? _emptyGallery,
                ),
          ),
        ],
      ),
      GoRoute(
        path: '/wrapped',
        builder: (_, __) => const WrappedScreen(),
      ),
      GoRoute(
        path: '/reviews',
        builder:
            (_, state) => ReviewsScreen(
              initialQuery: ReviewQuery.fromQueryParameters(
                state.uri.queryParameters,
              ),
            ),
      ),
    ],
  );
});

const _emptyGallery = GalleryArgs(urls: [], index: 0, title: '');

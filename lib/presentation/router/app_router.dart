import 'package:go_router/go_router.dart';
import 'package:sangh/presentation/router/app_routes.dart';
import 'package:sangh/presentation/screens/feed/feed_screen.dart';
import 'package:sangh/presentation/screens/groups/groups_screen.dart';
import 'package:sangh/presentation/screens/not_found/not_found_screen.dart';
import 'package:sangh/presentation/screens/notifications/notifications_screen.dart';
import 'package:sangh/presentation/screens/search/search_screen.dart';
import 'package:sangh/presentation/screens/shell/main_shell.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: AppRoutes.feed,
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(path: '/', redirect: (context, state) => AppRoutes.feed),
      // Each branch has its own navigator, so a tab keeps its place.
      // The order matches the tabs in MainShell.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.feed,
                builder: (context, state) => const FeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.groups,
                builder: (context, state) => const GroupsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                builder: (context, state) => const NotificationsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

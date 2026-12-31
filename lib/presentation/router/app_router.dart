import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/router/app_routes.dart';
import 'package:sangh/presentation/screens/feed/feed_screen.dart';
import 'package:sangh/presentation/screens/groups/groups_screen.dart';
import 'package:sangh/presentation/screens/not_found/not_found_screen.dart';
import 'package:sangh/presentation/screens/notifications/notifications_screen.dart';
import 'package:sangh/presentation/screens/search/search_screen.dart';
import 'package:sangh/presentation/screens/shell/main_shell.dart';
import 'package:sangh/presentation/screens/update/update_screen.dart';

GoRouter createRouter(SessionCubit session) {
  return GoRouter(
    initialLocation: AppRoutes.feed,
    refreshListenable: _StreamListenable(session.stream),
    redirect: (context, state) => _redirect(session.state, state.uri.path),
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      GoRoute(path: '/', redirect: (context, state) => AppRoutes.feed),
      GoRoute(
        path: AppRoutes.update,
        builder: (context, state) => const UpdateScreen(),
      ),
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

/// The one place that decides who may see what. Until sign-in exists (task A3),
/// someone signed out still sees the empty tabs.
String? _redirect(SessionState session, String path) => switch (session) {
  SessionUpdateRequired() => path == AppRoutes.update ? null : AppRoutes.update,
  SessionSignedOut() ||
  SessionSignedIn() => path == AppRoutes.update ? AppRoutes.feed : null,
};

/// Makes the router run its redirect again on every event.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

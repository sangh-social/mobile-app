import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sangh/di/get_it.dart';
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/code_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/email_cubit.dart';
import 'package:sangh/presentation/router/app_routes.dart';
import 'package:sangh/presentation/screens/feed/feed_screen.dart';
import 'package:sangh/presentation/screens/groups/groups_screen.dart';
import 'package:sangh/presentation/screens/not_found/not_found_screen.dart';
import 'package:sangh/presentation/screens/notifications/notifications_screen.dart';
import 'package:sangh/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:sangh/presentation/screens/search/search_screen.dart';
import 'package:sangh/presentation/screens/shell/main_shell.dart';
import 'package:sangh/presentation/screens/sign_in/code_screen.dart';
import 'package:sangh/presentation/screens/sign_in/email_screen.dart';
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
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<EmailCubit>(),
          child: const EmailScreen(),
        ),
        routes: [
          GoRoute(
            path: AppRoutes.code.split('/').last,
            // The email comes along as `extra`, so it is never part of a path.
            redirect: (context, state) =>
                state.extra is String ? null : AppRoutes.signIn,
            builder: (context, state) => BlocProvider(
              create: (_) => getIt<CodeCubit>(param1: state.extra),
              child: const CodeScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        // Without an animation, because onboarding may turn out to be done and
        // lead back at once. The tabs cannot open again while they still slide out.
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: BlocProvider(
            create: (_) => getIt<OnboardingCubit>()..load(),
            child: const OnboardingScreen(),
          ),
        ),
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

/// The one place that decides who may see what. It looks only at the session, never
/// at the screen someone saw last.
String? _redirect(SessionState session, String path) {
  final (allowed, otherwise) = switch (session) {
    SessionUpdateRequired() => (path == AppRoutes.update, AppRoutes.update),
    SessionSignedOut() => (_isSignIn(path), AppRoutes.signIn),
    SessionSignedIn(onboarded: false) => (
      path == AppRoutes.onboarding,
      AppRoutes.onboarding,
    ),
    SessionSignedIn(onboarded: true) => (
      path != AppRoutes.update &&
          path != AppRoutes.onboarding &&
          !_isSignIn(path),
      AppRoutes.feed,
    ),
  };
  return allowed ? null : otherwise;
}

bool _isSignIn(String path) =>
    path == AppRoutes.signIn || path == AppRoutes.code;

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

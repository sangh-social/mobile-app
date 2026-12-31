import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/domain/utils/session_event.dart';
import 'package:sangh/presentation/app.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/router/app_router.dart';
import 'package:sangh/presentation/router/app_routes.dart';
import 'package:sangh/presentation/screens/feed/feed_screen.dart';
import 'package:sangh/presentation/screens/groups/groups_screen.dart';
import 'package:sangh/presentation/screens/not_found/not_found_screen.dart';
import 'package:sangh/presentation/screens/notifications/notifications_screen.dart';
import 'package:sangh/presentation/screens/search/search_screen.dart';
import 'package:sangh/presentation/screens/update/update_screen.dart';

import '../helpers/fake_repositories.dart';

void main() {
  late GoRouter router;
  late FakeSessionRepository session;

  Future<void> pumpApp(WidgetTester tester) async {
    session = FakeSessionRepository();
    final cubit = SessionCubit(session, FakeAppVersionRepository());
    addTearDown(cubit.close);
    router = createRouter(cubit);
    addTearDown(router.dispose);
    await tester.pumpWidget(SanghApp(router: router));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the feed', (tester) async {
    await pumpApp(tester);
    expect(find.byType(FeedScreen), findsOneWidget);
  });

  testWidgets('each tab opens its screen', (tester) async {
    await pumpApp(tester);
    final screens = {
      'Groups': (GroupsScreen, AppRoutes.groups),
      'Search': (SearchScreen, AppRoutes.search),
      'Notifications': (NotificationsScreen, AppRoutes.notifications),
      'Feed': (FeedScreen, AppRoutes.feed),
    };
    for (final MapEntry(key: tab, value: (screen, path)) in screens.entries) {
      await tester.tap(find.bySemanticsLabel(tab).last);
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget, reason: tab);
      expect(router.state.uri.path, path);
    }
  });

  testWidgets('a tab keeps its place while another is open', (tester) async {
    await pumpApp(tester);
    final before = tester.element(find.byType(FeedScreen));
    await tester.tap(find.bySemanticsLabel('Groups'));
    await tester.pumpAndSettle();
    expect(find.byType(FeedScreen), findsNothing);
    await tester.tap(find.bySemanticsLabel('Feed'));
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(FeedScreen)), same(before));
  });

  testWidgets('the root path goes to the feed', (tester) async {
    await pumpApp(tester);
    router.go('/');
    await tester.pumpAndSettle();
    expect(find.byType(FeedScreen), findsOneWidget);
  });

  testWidgets('a required update blocks every screen', (tester) async {
    await pumpApp(tester);
    session.controller.add(SessionEvent.updateRequired);
    await tester.pumpAndSettle();
    expect(find.byType(UpdateScreen), findsOneWidget);
    expect(router.canPop(), isFalse);
    router.go(AppRoutes.groups);
    await tester.pumpAndSettle();
    expect(find.byType(UpdateScreen), findsOneWidget);
  });

  testWidgets('the update screen cannot be opened without a reason', (
    tester,
  ) async {
    await pumpApp(tester);
    router.go(AppRoutes.update);
    await tester.pumpAndSettle();
    expect(find.byType(FeedScreen), findsOneWidget);
  });

  testWidgets('an unknown path offers a way back to the feed', (tester) async {
    await pumpApp(tester);
    router.go('/nope');
    await tester.pumpAndSettle();
    expect(find.byType(NotFoundScreen), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(FeedScreen), findsOneWidget);
  });
}

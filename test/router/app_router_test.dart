import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/di/get_it.dart';
import 'package:sangh/domain/utils/session_event.dart';
import 'package:sangh/presentation/app.dart';
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/code_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/email_cubit.dart';
import 'package:sangh/presentation/router/app_router.dart';
import 'package:sangh/presentation/router/app_routes.dart';
import 'package:sangh/presentation/screens/feed/feed_screen.dart';
import 'package:sangh/presentation/screens/groups/groups_screen.dart';
import 'package:sangh/presentation/screens/not_found/not_found_screen.dart';
import 'package:sangh/presentation/screens/notifications/notifications_screen.dart';
import 'package:sangh/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:sangh/presentation/screens/search/search_screen.dart';
import 'package:sangh/presentation/screens/sign_in/code_screen.dart';
import 'package:sangh/presentation/screens/sign_in/email_screen.dart';
import 'package:sangh/presentation/screens/update/update_screen.dart';

import '../helpers/fake_repositories.dart';

void main() {
  late GoRouter router;
  late FakeSessionRepository session;
  late FakeAuthRepository auth;
  late FakeProfileRepository profile;

  setUp(() {
    auth = FakeAuthRepository();
    profile = FakeProfileRepository();
  });
  tearDown(getIt.reset);

  /// Starts the app as the phone would, with what the last visit saved.
  Future<void> pumpApp(
    WidgetTester tester, {
    bool signedIn = true,
    bool onboarded = true,
  }) async {
    session = FakeSessionRepository()
      ..saved = Right(signedIn)
      ..onboarded = Right(onboarded);
    final cubit = SessionCubit(session, FakeAppVersionRepository());
    addTearDown(cubit.close);
    getIt
      ..registerFactory(() => EmailCubit(auth))
      ..registerFactoryParam<CodeCubit, String, void>(
        (email, _) => CodeCubit(auth, cubit, email),
      )
      ..registerFactory(() => OnboardingCubit(profile, cubit));
    await cubit.restore();
    router = createRouter(cubit);
    addTearDown(router.dispose);
    await tester.pumpWidget(SanghApp(router: router));
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'asha@example.com');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(CodeScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
  }

  group('the redirect', () {
    const everywhere = [
      AppRoutes.feed,
      AppRoutes.groups,
      AppRoutes.search,
      AppRoutes.notifications,
      AppRoutes.signIn,
      AppRoutes.code,
      AppRoutes.onboarding,
      AppRoutes.update,
    ];

    testWidgets('signed out: only sign-in', (tester) async {
      await pumpApp(tester, signedIn: false);
      expect(find.byType(EmailScreen), findsOneWidget);
      for (final path in everywhere) {
        router.go(path);
        await tester.pumpAndSettle();
        // The code screen needs an email, so its path alone does not open it.
        expect(router.state.uri.path, AppRoutes.signIn, reason: path);
      }
    });

    testWidgets('not onboarded: only onboarding', (tester) async {
      await pumpApp(tester, onboarded: false);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      for (final path in everywhere) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.onboarding, reason: path);
      }
    });

    testWidgets('onboarded: no way back to sign-in', (tester) async {
      await pumpApp(tester);
      for (final path in [
        AppRoutes.signIn,
        AppRoutes.code,
        AppRoutes.onboarding,
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.feed, reason: path);
      }
    });

    testWidgets('a session that ends opens sign-in', (tester) async {
      await pumpApp(tester);
      session.controller.add(SessionEvent.ended);
      await tester.pumpAndSettle();
      expect(find.byType(EmailScreen), findsOneWidget);
    });
  });

  group('signing in', () {
    testWidgets('a new user goes from email to code to details to feed', (
      tester,
    ) async {
      auth.onVerify = () => Right(signedIn(onboarded: false));
      await pumpApp(tester, signedIn: false);
      await signIn(tester);
      expect(find.byType(OnboardingScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Asha Rao');
      await tester.enterText(find.byType(TextField).last, 'Asha.R');
      await tester.pump(OnboardingCubit.typingPause);
      await tester.ensureVisible(find.text("I'm 18 or older"));
      await tester.pump();
      await tester.tap(find.text("I'm 18 or older"));
      await tester.pump();
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(profile.calls, [
        'get',
        'check asha.r',
        'age',
        'update Asha Rao asha.r',
      ]);
      expect(find.byType(FeedScreen), findsOneWidget);
      expect(router.canPop(), isFalse);
    });

    testWidgets('someone who has an account goes straight to the feed', (
      tester,
    ) async {
      await pumpApp(tester, signedIn: false);
      await signIn(tester);
      expect(find.byType(FeedScreen), findsOneWidget);
      expect(find.textContaining('Welcome back'), findsNothing);
    });

    testWidgets('a restored account is welcomed on the next screen', (
      tester,
    ) async {
      auth.onVerify = () => Right(signedIn(restored: true));
      await pumpApp(tester, signedIn: false);
      await signIn(tester);
      expect(find.byType(FeedScreen), findsOneWidget);
      expect(find.textContaining('Welcome back'), findsOneWidget);
    });

    testWidgets(
      'leaving the details screen gives the next user a clean start',
      (tester) async {
        auth.onVerify = () => Right(signedIn(onboarded: false));
        profile.onGet = () => Right(newUser(name: 'Wrong Account'));
        await pumpApp(tester, signedIn: false);
        await signIn(tester);
        expect(find.text('Wrong Account'), findsWidgets);
        await tester.ensureVisible(find.text('Use a different email'));
        await tester.pump();
        await tester.tap(find.text('Use a different email'));
        await tester.pumpAndSettle();
        expect(session.signOuts, 1);
        expect(find.byType(EmailScreen), findsOneWidget);
        expect(find.text('asha@example.com'), findsNothing);
        expect(router.canPop(), isFalse);

        profile.onGet = () => Right(newUser());
        await signIn(tester);
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.text('Wrong Account'), findsNothing);
      },
    );

    testWidgets('going back to the email keeps what was typed', (tester) async {
      auth.onVerify = () => Left(apiFailure('invalid_code'));
      await pumpApp(tester, signedIn: false);
      await signIn(tester);
      await tester.tap(find.text('Use a different email'));
      await tester.pumpAndSettle();
      expect(find.byType(EmailScreen), findsOneWidget);
      expect(find.text('asha@example.com'), findsOneWidget);
    });
  });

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

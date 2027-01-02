import 'package:either_dart/either.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sangh/gen/assets.gen.dart';
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/code_cubit.dart';
import 'package:sangh/presentation/cubits/sign_in/email_cubit.dart';
import 'package:sangh/presentation/screens/feed/feed_screen.dart';
import 'package:sangh/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:sangh/presentation/screens/sign_in/code_screen.dart';
import 'package:sangh/presentation/screens/sign_in/email_screen.dart';
import 'package:sangh/presentation/screens/widgets/floating_nav_bar.dart';

import 'fake_repositories.dart';
import 'test_app.dart';

typedef OpenScreen = Future<void> Function(WidgetTester, Brightness);

/// The screens of sign-in and onboarding, filled in like the design.
final Map<String, OpenScreen> keyScreens = {
  'email': (tester, brightness) => _pump(
    tester,
    brightness,
    BlocProvider(
      create: (_) => EmailCubit(FakeAuthRepository()),
      child: const EmailScreen(),
    ),
  ),
  'code': _openCode,
  'wrong_code': (tester, brightness) async {
    await _openCode(tester, brightness);
    await tester.enterText(find.byType(TextField), '529013');
    await tester.pump();
  },
  'details': (tester, brightness) async {
    final profile = FakeProfileRepository()
      ..onGet = () => Right(newUser(name: 'Aarav Mehta', handle: 'aarav.m'));
    await _pump(
      tester,
      brightness,
      BlocProvider(
        create: (_) => OnboardingCubit(profile, _session())..load(),
        child: const OnboardingScreen(),
      ),
    );
    await tester.pump(OnboardingCubit.typingPause);
    await tester.ensureVisible(find.text("I'm 18 or older"));
    await tester.pump();
    await tester.tap(find.text("I'm 18 or older"));
    await tester.pumpAndSettle();
  },
  'empty_feed': (tester, brightness) => _pump(
    tester,
    brightness,
    Scaffold(
      extendBody: true,
      body: const FeedScreen(),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: 0,
        onSelected: (_) {},
        items: [
          FloatingNavBarItem(icon: Assets.icons.feed, label: 'Feed'),
          FloatingNavBarItem(icon: Assets.icons.groups, label: 'Groups'),
          FloatingNavBarItem(icon: Assets.icons.search, label: 'Search'),
          FloatingNavBarItem(
            icon: Assets.icons.notifications,
            label: 'Notifications',
          ),
        ],
      ),
    ),
  ),
};

Future<void> _openCode(WidgetTester tester, Brightness brightness) {
  final auth = FakeAuthRepository()
    ..onVerify = () => Left(apiFailure('invalid_code'));
  return _pump(
    tester,
    brightness,
    BlocProvider(
      create: (_) => CodeCubit(auth, _session(), 'aarav@example.com'),
      child: const CodeScreen(),
    ),
  );
}

SessionCubit _session() {
  final session = SessionCubit(
    FakeSessionRepository(),
    FakeAppVersionRepository(),
  );
  addTearDown(session.close);
  return session;
}

Future<void> _pump(
  WidgetTester tester,
  Brightness brightness,
  Widget screen,
) async {
  await tester.pumpWidget(testApp(screen, brightness: brightness));
  // Icons are read from files, which needs real time.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sangh/data/repositories/profile_repository_impl.dart';
import 'package:sangh/data/repositories/session_repository_impl.dart';
import 'package:sangh/data/utils/api_client.dart';
import 'package:sangh/data/utils/session_events.dart';
import 'package:sangh/di/get_it.dart';
import 'package:sangh/domain/utils/flavor.dart';
import 'package:sangh/presentation/app.dart';
import 'package:sangh/presentation/cubits/onboarding/onboarding_cubit.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';
import 'package:sangh/presentation/router/app_router.dart';
import 'package:sangh/presentation/screens/feed/feed_screen.dart';
import 'package:sangh/presentation/screens/onboarding/widgets/details_form.dart';
import 'package:sangh_api/sangh_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_phone.dart';
import '../helpers/fake_repositories.dart';
import '../helpers/fake_server.dart';

/// The phone says onboarded, the server says not. Everything is real except the
/// server.
void main() {
  late FakeServer server;
  late SanghApi api;
  late SessionRepositoryImpl sessions;

  tearDown(getIt.reset);

  Future<void> pumpApp(WidgetTester tester, {required bool onboarded}) async {
    setUpFakePhone(secure: savedTokens);
    server = FakeServer(
      (request) => request.path == '/me'
          ? json(200, meJson(onboarded: onboarded))
          : apiError(403, 'onboarding_required'),
    );
    final storage = createStorage();
    final events = SessionEvents();
    api = createApiClient(
      flavor: Flavor.prod,
      appVersion: '0.1.0',
      storage: storage,
      events: events,
      adapter: server,
    );
    sessions = SessionRepositoryImpl(
      api,
      storage,
      events,
      SharedPreferencesAsync(),
    );
    await sessions.saveOnboarded(true);
    final cubit = SessionCubit(sessions, FakeAppVersionRepository());
    addTearDown(cubit.close);
    getIt.registerFactory(
      () => OnboardingCubit(ProfileRepositoryImpl(api), cubit),
    );
    await cubit.restore();
    final router = createRouter(cubit);
    addTearDown(router.dispose);
    await tester.pumpWidget(SanghApp(router: router));
    await tester.pumpAndSettle();
    expect(find.byType(FeedScreen), findsOneWidget);
  }

  /// Any request that needs onboarding.
  Future<void> gatedCall(WidgetTester tester) async {
    Object? error;
    // Not awaited: only pumping moves time forward in a widget test.
    unawaited(
      api.getAuthApi().logout().then<void>(
        (_) {},
        onError: (Object e) {
          error = e;
        },
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect((error! as DioException).response?.statusCode, 403);
  }

  testWidgets('a refused request opens onboarding, also after a restart', (
    tester,
  ) async {
    await pumpApp(tester, onboarded: false);
    await gatedCall(tester);
    expect(find.byType(DetailsForm), findsOneWidget);
    expect((await sessions.isOnboarded()).right, isFalse);
  });

  testWidgets('a server that contradicts itself does not cause a loop', (
    tester,
  ) async {
    await pumpApp(tester, onboarded: true);
    for (var i = 0; i < 3; i++) {
      await gatedCall(tester);
      expect(find.byType(FeedScreen), findsOneWidget);
    }
    expect(server.count('/me'), 1);
  });
}

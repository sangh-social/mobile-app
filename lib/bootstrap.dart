import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sangh/di/get_it.dart';
import 'package:sangh/domain/utils/flavor.dart';
import 'package:sangh/presentation/app.dart';
import 'package:sangh/presentation/cubits/session/session_cubit.dart';

/// Starts the app. Each `main_<flavor>.dart` calls this with its own flavor.
Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(flavor);
  final session = getIt<SessionCubit>();
  await session.restore();
  unawaited(session.checkVersion()); // slow networks must not delay the start
  runApp(SanghApp(router: getIt()));
}

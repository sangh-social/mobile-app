import 'package:flutter/widgets.dart';
import 'package:sangh/di/get_it.dart';
import 'package:sangh/domain/utils/flavor.dart';
import 'package:sangh/presentation/app.dart';

/// Starts the app. Each `main_<flavor>.dart` calls this with its own flavor.
Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(flavor);
  runApp(SanghApp(router: getIt()));
}

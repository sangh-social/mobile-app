import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/di/get_it.config.dart';
import 'package:sangh/domain/utils/flavor.dart';

final GetIt getIt = GetIt.instance;

/// Registers everything the app injects. The flavor's name is the injectable
/// environment, so a class can be registered for one flavor only.
@InjectableInit(ignoreUnregisteredTypes: [Flavor])
Future<void> configureDependencies(Flavor flavor) async {
  getIt.registerSingleton(flavor);
  await getIt.init(environment: flavor.name);
}

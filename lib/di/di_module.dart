import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:sangh/presentation/router/app_router.dart';

/// Classes from packages, which cannot carry an injectable annotation.
@module
abstract class InjectableModule {
  @lazySingleton
  GoRouter get router => createRouter();
}

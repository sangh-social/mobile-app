import 'dart:async';

import 'package:either_dart/either.dart';
import 'package:sangh/data/utils/app_error.dart';
import 'package:sangh/domain/repositories/app_version_repository.dart';
import 'package:sangh/domain/repositories/session_repository.dart';
import 'package:sangh/domain/utils/session_event.dart';

class FakeSessionRepository implements SessionRepository {
  final controller = StreamController<SessionEvent>.broadcast();
  Either<AppError, bool> saved = const Right(false);

  @override
  Stream<SessionEvent> get events => controller.stream;

  @override
  Future<Either<AppError, bool>> hasSession() async => saved;
}

class FakeAppVersionRepository implements AppVersionRepository {
  Either<AppError, bool> updateRequired = const Right(false);

  @override
  Future<Either<AppError, bool>> isUpdateRequired() async => updateRequired;
}

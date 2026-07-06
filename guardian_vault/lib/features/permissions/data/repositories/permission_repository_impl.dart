/// Permission repository implementation.
///
/// Bridges domain ↔ data. Caches the OS-level status, overlays the user's
/// "skipped" flag, and converts exceptions to typed [Failure]s.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../domain/entities/permission_entity.dart';
import '../../domain/repositories/permission_repository.dart';
import '../datasources/permission_local_data_source.dart';
import '../datasources/permission_system_data_source.dart';

class PermissionRepositoryImpl implements PermissionRepository {
  PermissionRepositoryImpl({
    required PermissionSystemDataSource system,
    required PermissionLocalDataSource local,
  })  : _system = system,
        _local = local;

  final PermissionSystemDataSource _system;
  final PermissionLocalDataSource _local;

  @override
  Future<Either<Failure, PermissionEntity>> check(AppPermission p) async {
    try {
      final status = await _system.statusOf(p);
      final skipped = await _local.getSkipped();
      await _local.setLastCheckedAt(p, DateTime.now());
      return right(PermissionEntity(
        permission: p,
        status: status,
        lastCheckedAt: DateTime.now(),
        lastReason: skipped.contains(p.name) ? 'user_skipped' : null,
      ));
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('PermissionRepository.check($p) unknown error', e, st);
      return left(UnknownFailure('Permission check failed', e, st));
    }
  }

  @override
  Future<Either<Failure, PermissionEntity>> request(AppPermission p) async {
    try {
      final status = await _system.request(p);
      await _local.setLastCheckedAt(p, DateTime.now());
      // If we successfully prompt, clear any prior "skipped" flag.
      if (status == PermissionStatusKind.granted) {
        await _local.clearSkipped(p);
      }
      return right(PermissionEntity(
        permission: p,
        status: status,
        lastCheckedAt: DateTime.now(),
      ));
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('PermissionRepository.request($p) unknown error', e, st);
      return left(UnknownFailure('Permission request failed', e, st));
    }
  }

  @override
  Future<Either<Failure, List<PermissionEntity>>> checkAll() async {
    try {
      final results = await Future.wait(
        AppPermission.values.map((p) => check(p)),
      );
      final failures = results.where((r) => r.isLeft()).toList();
      if (failures.isNotEmpty) {
        return left(failures.first.fold(
          (f) => f,
          (_) => const UnknownFailure(),
        ));
      }
      return right(
        results.map((r) => r.getOrElse(() => throw StateError(''))).toList(),
      );
    } on Object catch (e, st) {
      return left(UnknownFailure('checkAll failed', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> openAppSettings() async {
    try {
      await _system.openAppSettings();
      return right(unit);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('PermissionRepository.openAppSettings unknown', e, st);
      return left(UnknownFailure('Could not open settings', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> markSkipped(AppPermission p) async {
    try {
      await _local.markSkipped(p);
      return right(unit);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      return left(UnknownFailure('Could not mark skipped', e, st));
    }
  }
}

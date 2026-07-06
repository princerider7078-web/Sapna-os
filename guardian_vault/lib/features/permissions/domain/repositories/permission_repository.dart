/// Permission repository contract.
///
/// UI / usecases depend on this — never on the implementation.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/permission_entity.dart';

abstract class PermissionRepository {
  /// Check the current status of [permission] without prompting.
  Future<Either<Failure, PermissionEntity>> check(AppPermission permission);

  /// Request [permission]. May show OS dialog.
  Future<Either<Failure, PermissionEntity>> request(AppPermission permission);

  /// Check all permissions at once.
  Future<Either<Failure, List<PermissionEntity>>> checkAll();

  /// Open the system app-settings page so the user can flip a
  /// permanently-denied permission back on.
  Future<Either<Failure, Unit>> openAppSettings();

  /// Mark a permission as user-skipped (without re-prompting).
  Future<Either<Failure, Unit>> markSkipped(AppPermission permission);
}

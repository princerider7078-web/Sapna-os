import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/permission_entity.dart';
import '../../domain/repositories/permission_repository.dart';

class CheckAllPermissionsUsecase {
  CheckAllPermissionsUsecase(this._repo);
  final PermissionRepository _repo;

  Future<Either<Failure, List<PermissionEntity>>> call() => _repo.checkAll();
}

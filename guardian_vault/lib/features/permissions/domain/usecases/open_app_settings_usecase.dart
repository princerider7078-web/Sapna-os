import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/permission_repository.dart';

class OpenAppSettingsUsecase {
  OpenAppSettingsUsecase(this._repo);
  final PermissionRepository _repo;

  Future<Either<Failure, Unit>> call() => _repo.openAppSettings();
}

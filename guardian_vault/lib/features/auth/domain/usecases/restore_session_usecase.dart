import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class RestoreSessionUsecase {
  RestoreSessionUsecase(this._repo);
  final AuthRepository _repo;

  Future<Either<Failure, UserEntity?>> call() => _repo.restoreSession();
}

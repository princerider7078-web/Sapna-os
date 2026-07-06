import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository.dart';

class LogoutUsecase {
  LogoutUsecase(this._repo);
  final AuthRepository _repo;

  Future<Either<Failure, Unit>> call() => _repo.logout();
}

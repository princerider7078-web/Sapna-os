import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository.dart';

class ForgotPasswordUsecase {
  ForgotPasswordUsecase(this._repo);
  final AuthRepository _repo;

  Future<Either<Failure, Unit>> call(String email) {
    return _repo.forgotPassword(email);
  }
}

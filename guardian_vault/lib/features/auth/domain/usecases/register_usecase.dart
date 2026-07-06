import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class RegisterUsecase {
  RegisterUsecase(this._repo);
  final AuthRepository _repo;

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _repo.register(
      email: email,
      password: password,
      displayName: displayName,
    );
  }
}

/// Login usecase.
///
/// Thin wrapper around [AuthRepository.login]. Exists so the presentation
/// layer depends on usecases, not repositories — keeps the dependency
/// direction consistent (presentation -> domain -> data).
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class LoginUsecase {
  LoginUsecase(this._repo);
  final AuthRepository _repo;

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
  }) {
    return _repo.login(email: email, password: password);
  }
}

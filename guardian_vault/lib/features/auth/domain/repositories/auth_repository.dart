/// Auth repository contract (domain layer).
///
/// Implementations live in `data/repositories/`. UI / usecases depend on
/// this abstract class — never on the implementation.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthRepository {
  /// Register a new user with email + password.
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    String? displayName,
  });

  /// Log in with email + password.
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  /// Send a password reset email.
  Future<Either<Failure, Unit>> forgotPassword(String email);

  /// Log out the current user.
  Future<Either<Failure, Unit>> logout();

  /// Restore the previous session (if any). Called at app start.
  Future<Either<Failure, UserEntity?>> restoreSession();

  /// Stream of auth state changes (login / logout / token refresh).
  Stream<AuthStateChange> get authStateChanges;
}

/// Concrete states emitted by [AuthRepository.authStateChanges].
sealed class AuthStateChange {
  const AuthStateChange();
}

class AuthStateChangeInitial extends AuthStateChange {
  const AuthStateChangeInitial();
}

class AuthStateChangeAuthenticated extends AuthStateChange {
  const AuthStateChangeAuthenticated(this.user);
  final UserEntity user;
}

class AuthStateChangeUnauthenticated extends AuthStateChange {
  const AuthStateChangeUnauthenticated();
}

class AuthStateChangeTokenRefreshed extends AuthStateChange {
  const AuthStateChangeTokenRefreshed(this.user);
  final UserEntity user;
}

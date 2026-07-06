/// Auth repository implementation.
///
/// Bridges the domain layer (which knows nothing about Supabase) and the
/// data layer (which talks to Supabase). Converts exceptions -> Failures.
library;

import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/session/session_manager.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_session_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required NetworkInfo networkInfo,
    required SessionManager sessionManager,
  })  : _remote = remote,
        _networkInfo = networkInfo,
        _sessionManager = sessionManager;

  final AuthRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  final SessionManager _sessionManager;

  late final StreamController<AuthStateChange> _stateController =
      StreamController<AuthStateChange>.broadcast();

  @override
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (!await _networkInfo.isConnected) {
      return left(const NetworkFailure());
    }
    try {
      final response = await _remote.register(
        email: email,
        password: password,
        displayName: displayName,
      );
      if (response.session == null || response.user == null) {
        // Email verification required — return a user without a session.
        final user = UserEntityMapper.fromSupabase(response.user!);
        AppLogger.i('AuthRepository.register: email verification required');
        return right(user);
      }
      await _sessionManager.persist(response.session!);
      final isAdmin = await _remote.fetchIsAdmin(response.user!.id);
      final user = UserEntityMapper.fromSupabase(response.user!)
          .copyWith(isAdmin: isAdmin);
      _stateController.add(AuthStateChangeAuthenticated(user));
      return right(user);
    } on AuthException catch (e) {
      return left(_mapAuthException(e));
    } on UnknownException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('AuthRepository.register unknown error', e, st);
      return left(UnknownFailure('Registration failed', e, st));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    if (!await _networkInfo.isConnected) {
      return left(const NetworkFailure());
    }
    try {
      final response = await _remote.login(
        email: email,
        password: password,
      );
      if (response.session == null || response.user == null) {
        return left(const UnknownFailure('Login returned no session'));
      }
      await _sessionManager.persist(response.session!);
      final isAdmin = await _remote.fetchIsAdmin(response.user!.id);
      final user = UserEntityMapper.fromSupabase(response.user!)
          .copyWith(isAdmin: isAdmin);
      _stateController.add(AuthStateChangeAuthenticated(user));
      return right(user);
    } on AuthException catch (e) {
      return left(_mapAuthException(e));
    } on UnknownException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('AuthRepository.login unknown error', e, st);
      return left(UnknownFailure('Login failed', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> forgotPassword(String email) async {
    if (!await _networkInfo.isConnected) {
      return left(const NetworkFailure());
    }
    try {
      await _remote.resetPassword(email);
      return right(unit);
    } on AuthException catch (e) {
      return left(_mapAuthException(e));
    } on Object catch (e, st) {
      AppLogger.e('AuthRepository.forgotPassword unknown error', e, st);
      return left(UnknownFailure('Password reset failed', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _remote.signOut();
    } finally {
      // Always clear local state, even if remote signOut failed.
      await _sessionManager.clearLocal();
      _stateController.add(const AuthStateChangeUnauthenticated());
    }
    return right(unit);
  }

  @override
  Future<Either<Failure, UserEntity?>> restoreSession() async {
    try {
      final session = await _sessionManager.restore();
      if (session == null) {
        _stateController.add(const AuthStateChangeUnauthenticated());
        return right(null);
      }
      final isAdmin = await _remote.fetchIsAdmin(session.user.id);
      final user = UserEntityMapper.fromSupabase(session.user)
          .copyWith(isAdmin: isAdmin);
      _stateController.add(AuthStateChangeAuthenticated(user));
      return right(user);
    } on Object catch (e, st) {
      AppLogger.e('AuthRepository.restoreSession failed', e, st);
      return left(UnknownFailure('Session restore failed', e, st));
    }
  }

  @override
  Stream<AuthStateChange> get authStateChanges => _stateController.stream;

  /// Map Supabase AuthExceptions to typed [Failure]s so the UI can render
  /// appropriate messages without parsing strings.
  Failure _mapAuthException(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid credentials') ||
        msg.contains('invalid login')) {
      return const InvalidCredentialsFailure();
    }
    if (msg.contains('already registered') ||
        msg.contains('already been registered') ||
        msg.contains('user already registered')) {
      return const EmailAlreadyInUseFailure();
    }
    if (msg.contains('password should be') ||
        msg.contains('weak password') ||
        msg.contains('password is too weak')) {
      return const WeakPasswordFailure();
    }
    if (msg.contains('email') && msg.contains('invalid')) {
      return const InvalidEmailFailure();
    }
    if (msg.contains('email not confirmed') ||
        msg.contains('not confirmed')) {
      return const EmailNotConfirmedFailure();
    }
    return UnknownFailure(e.message, e, StackTrace.current);
  }
}

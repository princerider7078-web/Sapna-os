/// Auth state for the whole app.
///
/// One [AuthStateNotifier] drives both UI (consumer widgets) and the
/// GoRouter redirect logic (via [goRouterProvider]).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../domain/entities/user_entity.dart';
import 'auth_providers.dart';

sealed class AuthState {
  const AuthState();
}

class AuthStateInitial extends AuthState {
  const AuthStateInitial();
}

class AuthStateLoading extends AuthState {
  const AuthStateLoading();
}

class AuthStateAuthenticated extends AuthState {
  const AuthStateAuthenticated(this.user);
  final UserEntity user;
}

class AuthStateUnauthenticated extends AuthState {
  const AuthStateUnauthenticated();
}

class AuthStateError extends AuthState {
  const AuthStateError(this.failure);
  final Failure failure;
}

class AuthStateNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // Kick off session restore on first build.
    Future.microtask(restore);
    return const AuthStateInitial();
  }

  Future<void> restore() async {
    state = const AuthStateLoading();
    final usecase = ref.read(restoreSessionUsecaseProvider);
    final result = await usecase();
    state = result.fold(
      (failure) => AuthStateError(failure),
      (user) => user == null
          ? const AuthStateUnauthenticated()
          : AuthStateAuthenticated(user),
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AuthStateLoading();
    final usecase = ref.read(loginUsecaseProvider);
    final result = await usecase(email: email, password: password);
    state = result.fold(
      (failure) {
        AppLogger.w('AuthStateNotifier.login failed: ${failure.message}');
        return AuthStateError(failure);
      },
      (user) => AuthStateAuthenticated(user),
    );
  }

  Future<void> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AuthStateLoading();
    final usecase = ref.read(registerUsecaseProvider);
    final result = await usecase(
      email: email,
      password: password,
      displayName: displayName,
    );
    state = result.fold(
      (failure) {
        AppLogger.w('AuthStateNotifier.register failed: ${failure.message}');
        return AuthStateError(failure);
      },
      (user) => AuthStateAuthenticated(user),
    );
  }

  Future<void> logout() async {
    state = const AuthStateLoading();
    final usecase = ref.read(logoutUsecaseProvider);
    final result = await usecase();
    state = result.fold(
      (failure) => AuthStateError(failure),
      (_) => const AuthStateUnauthenticated(),
    );
  }

  Future<void> forgotPassword(String email) async {
    final usecase = ref.read(forgotPasswordUsecaseProvider);
    await usecase(email);
    // Don't change top-level state — forgot-password is a side action.
  }

  /// Reset back to unauthenticated (used after displaying an error).
  void resetToUnauthenticated() {
    state = const AuthStateUnauthenticated();
  }
}

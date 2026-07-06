import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/core/errors/failures.dart';
import 'package:guardian_vault/features/auth/domain/entities/user_entity.dart';
import 'package:guardian_vault/features/auth/providers/auth_state.dart';

// Stand-in stub for the auth state notifier's dependencies. We avoid pulling
// in the full Riverpod container by directly instantiating AuthState values
// and verifying equality / sealed-class behavior.

void main() {
  group('AuthState value equality', () {
    test('AuthStateInitial is singleton-like', () {
      expect(const AuthStateInitial(), const AuthStateInitial());
    });

    test('AuthStateAuthenticated carries user', () {
      final user = UserEntity(id: 'u1', email: 'a@b.co');
      final state = AuthStateAuthenticated(user);
      expect(state.user.id, 'u1');
      expect(state.user.email, 'a@b.co');
    });

    test('AuthStateError carries failure', () {
      const failure = NetworkFailure();
      const state = AuthStateError(failure);
      expect(state.failure, isA<NetworkFailure>());
    });

    test('AuthStateUnauthenticated is constant', () {
      expect(const AuthStateUnauthenticated(), const AuthStateUnauthenticated());
    });

    test('AuthStateLoading is constant', () {
      expect(const AuthStateLoading(), const AuthStateLoading());
    });
  });

  group('UserEntity', () {
    test('copyWith preserves unspecified fields', () {
      final u = UserEntity(
        id: 'u1',
        email: 'a@b.co',
        displayName: 'Alice',
        isAdmin: false,
      );
      final updated = u.copyWith(isAdmin: true);
      expect(updated.isAdmin, true);
      expect(updated.displayName, 'Alice');
      expect(updated.email, 'a@b.co');
    });
  });
}

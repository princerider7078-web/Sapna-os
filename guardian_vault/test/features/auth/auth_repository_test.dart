import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/core/errors/exceptions.dart';
import 'package:guardian_vault/core/errors/failures.dart';
import 'package:guardian_vault/core/network/network_info.dart';
import 'package:guardian_vault/core/session/session_manager.dart';
import 'package:guardian_vault/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:guardian_vault/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

// --- Mocks ---

class _MockNetworkInfo extends Mock implements NetworkInfo {}

class _MockRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class _MockSessionManager extends Mock implements SessionManager {}

void main() {
  late _MockNetworkInfo networkInfo;
  late _MockRemoteDataSource remote;
  late _MockSessionManager sessionManager;
  late AuthRepositoryImpl repo;

  setUp(() {
    networkInfo = _MockNetworkInfo();
    remote = _MockRemoteDataSource();
    sessionManager = _MockSessionManager();
    repo = AuthRepositoryImpl(
      remote: remote,
      networkInfo: networkInfo,
      sessionManager: sessionManager,
    );
  });

  group('AuthRepositoryImpl.login', () {
    test('returns NetworkFailure when offline', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      final result = await repo.login(email: 'a@b.co', password: 'abcd1234');
      expect(result.isLeft(), true);
      expect(result.fold((l) => l, (_) => null), isA<NetworkFailure>());
      verifyNever(() => remote.login(email: any(named: 'email'), password: any(named: 'password')));
    });
  });

  group('AuthRepositoryImpl.logout', () {
    test('always clears local session, even if remote signOut throws',
        () async {
      when(() => remote.signOut()).thenThrow(
        const UnknownException('boom'),
      );
      when(() => sessionManager.clearLocal()).thenAnswer((_) async {});
      final result = await repo.logout();
      expect(result.isRight(), true);
      verify(() => sessionManager.clearLocal()).called(1);
    });
  });

  group('AuthRepositoryImpl.forgotPassword', () {
    test('returns NetworkFailure when offline', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      final result = await repo.forgotPassword('a@b.co');
      expect(result.fold((l) => l, (_) => null), isA<NetworkFailure>());
    });
  });

  group('AuthRepositoryImpl.register', () {
    test('returns NetworkFailure when offline', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      final result = await repo.register(
        email: 'a@b.co',
        password: 'abcd1234',
      );
      expect(result.fold((l) => l, (_) => null), isA<NetworkFailure>());
    });
  });
}

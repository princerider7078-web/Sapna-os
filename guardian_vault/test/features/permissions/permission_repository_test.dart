import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/core/errors/exceptions.dart';
import 'package:guardian_vault/core/errors/failures.dart';
import 'package:guardian_vault/features/permissions/data/datasources/permission_local_data_source.dart';
import 'package:guardian_vault/features/permissions/data/datasources/permission_system_data_source.dart';
import 'package:guardian_vault/features/permissions/data/repositories/permission_repository_impl.dart';
import 'package:guardian_vault/features/permissions/domain/entities/permission_entity.dart';
import 'package:mocktail/mocktail.dart';

class _MockSystem extends Mock implements PermissionSystemDataSource {}
class _MockLocal extends Mock implements PermissionLocalDataSource {}

void main() {
  late _MockSystem system;
  late _MockLocal local;
  late PermissionRepositoryImpl repo;

  setUp(() {
    system = _MockSystem();
    local = _MockLocal();
    repo = PermissionRepositoryImpl(system: system, local: local);

    // Default stubs for local data source calls that happen on every check.
    when(() => local.getSkipped()).thenAnswer((_) async => <String>{});
    when(() => local.setLastCheckedAt(any(), any()))
        .thenAnswer((_) async {});
    when(() => local.clearSkipped(any())).thenAnswer((_) async {});
  });

  group('check', () {
    test('returns entity with granted status', () async {
      when(() => system.statusOf(AppPermission.photos))
          .thenAnswer((_) async => PermissionStatusKind.granted);
      final result = await repo.check(AppPermission.photos);
      expect(result.isRight(), true);
      final entity = result.getOrElse(() => throw StateError(''));
      expect(entity.status, PermissionStatusKind.granted);
      expect(entity.permission, AppPermission.photos);
    });

    test('returns UnknownFailure when system throws', () async {
      when(() => system.statusOf(AppPermission.contacts))
          .thenThrow(const UnknownException('boom'));
      final result = await repo.check(AppPermission.contacts);
      expect(result.isLeft(), true);
      expect(result.fold((l) => l, (_) => null), isA<UnknownFailure>());
    });

    test('autoStart returns notApplicable without hitting system', () async {
      when(() => system.statusOf(AppPermission.autoStart))
          .thenAnswer((_) async => PermissionStatusKind.notApplicable);
      final result = await repo.check(AppPermission.autoStart);
      final entity = result.getOrElse(() => throw StateError(''));
      expect(entity.status, PermissionStatusKind.notApplicable);
    });
  });

  group('request', () {
    test('clears skipped flag when granted', () async {
      when(() => system.request(AppPermission.notifications))
          .thenAnswer((_) async => PermissionStatusKind.granted);
      await repo.request(AppPermission.notifications);
      verify(() => local.clearSkipped(AppPermission.notifications)).called(1);
    });

    test('does NOT clear skipped when denied', () async {
      when(() => system.request(AppPermission.notifications))
          .thenAnswer((_) async => PermissionStatusKind.denied);
      await repo.request(AppPermission.notifications);
      verifyNever(() => local.clearSkipped(AppPermission.notifications));
    });
  });

  group('markSkipped', () {
    test('delegates to local', () async {
      when(() => local.markSkipped(AppPermission.videos))
          .thenAnswer((_) async {});
      final result = await repo.markSkipped(AppPermission.videos);
      expect(result.isRight(), true);
      verify(() => local.markSkipped(AppPermission.videos)).called(1);
    });
  });
}

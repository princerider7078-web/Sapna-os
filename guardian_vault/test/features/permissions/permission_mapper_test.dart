import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/features/permissions/data/models/permission_mapper.dart';
import 'package:guardian_vault/features/permissions/domain/entities/permission_entity.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  group('PermissionMapper.toDomain', () {
    test('granted', () {
      expect(
        PermissionMapper.toDomain(PermissionStatus.granted),
        PermissionStatusKind.granted,
      );
    });
    test('denied', () {
      expect(
        PermissionMapper.toDomain(PermissionStatus.denied),
        PermissionStatusKind.denied,
      );
    });
    test('permanentlyDenied', () {
      expect(
        PermissionMapper.toDomain(PermissionStatus.permanentlyDenied),
        PermissionStatusKind.permanentlyDenied,
      );
    });
    test('restricted', () {
      expect(
        PermissionMapper.toDomain(PermissionStatus.restricted),
        PermissionStatusKind.restricted,
      );
    });
    test('limited → granted (we treat partial as granted)', () {
      expect(
        PermissionMapper.toDomain(PermissionStatus.limited),
        PermissionStatusKind.granted,
      );
    });
  });

  group('PermissionMapper.toPlatform', () {
    test('autoStart maps to unknown (not a real OS permission)', () {
      expect(
        PermissionMapper.toPlatform(AppPermission.autoStart),
        Permission.unknown,
      );
    });
    test('photos maps to Permission.photos', () {
      expect(
        PermissionMapper.toPlatform(AppPermission.photos),
        Permission.photos,
      );
    });
    test('videos maps to Permission.videos', () {
      expect(
        PermissionMapper.toPlatform(AppPermission.videos),
        Permission.videos,
      );
    });
  });

  group('PermissionEntity', () {
    test('isUsable returns true for granted', () {
      const e = PermissionEntity(
        permission: AppPermission.photos,
        status: PermissionStatusKind.granted,
      );
      expect(e.isUsable, true);
    });
    test('isUsable returns true for notApplicable', () {
      const e = PermissionEntity(
        permission: AppPermission.autoStart,
        status: PermissionStatusKind.notApplicable,
      );
      expect(e.isUsable, true);
    });
    test('isUsable returns false for denied', () {
      const e = PermissionEntity(
        permission: AppPermission.photos,
        status: PermissionStatusKind.denied,
      );
      expect(e.isUsable, false);
    });
    test('isUsable returns false for skipped', () {
      const e = PermissionEntity(
        permission: AppPermission.photos,
        status: PermissionStatusKind.skipped,
      );
      expect(e.isUsable, false);
    });
    test('copyWith preserves permission field', () {
      const e = PermissionEntity(
        permission: AppPermission.notifications,
        status: PermissionStatusKind.notDetermined,
      );
      final updated = e.copyWith(status: PermissionStatusKind.granted);
      expect(updated.permission, AppPermission.notifications);
      expect(updated.status, PermissionStatusKind.granted);
    });
  });
}

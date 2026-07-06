import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/core/errors/failures.dart';
import 'package:guardian_vault/features/devices/domain/entities/device_entity.dart';

void main() {
  group('DeviceEntity', () {
    test('copyWith preserves unspecified fields', () {
      final d = DeviceEntity(
        id: 'dev-1',
        userId: 'user-1',
        deviceName: 'Pixel 8',
        deviceModel: 'Pixel 8',
        osVersion: '14',
        manufacturer: 'Google',
      );
      final updated = d.copyWith(lastSeenAt: DateTime(2026, 7, 5));
      expect(updated.id, 'dev-1');
      expect(updated.deviceName, 'Pixel 8');
      expect(updated.manufacturer, 'Google');
      expect(updated.lastSeenAt, DateTime(2026, 7, 5));
    });

    test('equality considers all fields', () {
      final a = DeviceEntity(id: 'dev-1', userId: 'u-1', deviceName: 'A');
      final b = DeviceEntity(id: 'dev-1', userId: 'u-1', deviceName: 'A');
      expect(a, b);
    });

    test('inequality on different id', () {
      final a = DeviceEntity(id: 'dev-1', userId: 'u-1', deviceName: 'A');
      final b = DeviceEntity(id: 'dev-2', userId: 'u-1', deviceName: 'A');
      expect(a == b, false);
    });
  });

  group('Failures (sanity)', () {
    test('NetworkFailure has default message', () {
      expect(const NetworkFailure().message, isNotEmpty);
    });
    test('UnknownFailure preserves cause', () {
      final cause = Exception('boom');
      final f = UnknownFailure('x', cause);
      expect(f.cause, cause);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/features/calls/domain/entities/call_log_entity.dart';

void main() {
  group('CallType', () {
    test('round-trips through string', () {
      for (final t in CallType.values) {
        expect(CallTypeX.fromString(t.string), t);
      }
    });

    test('unknown string falls back to missed', () {
      expect(CallTypeX.fromString('bogus'), CallType.missed);
    });
  });

  group('CallLogEntity', () {
    test('equality considers id + hash', () {
      final now = DateTime.now();
      final a = CallLogEntity(
        id: 'log-1',
        userId: 'u1',
        callType: CallType.incoming,
        phoneNumber: '+1234567890',
        occurredAt: now,
        durationSec: 30,
        hash: 'abc',
      );
      final b = CallLogEntity(
        id: 'log-1',
        userId: 'u1',
        callType: CallType.incoming,
        phoneNumber: '+1234567890',
        occurredAt: now,
        durationSec: 30,
        hash: 'abc',
      );
      expect(a, b);
    });

    test('different ids are unequal', () {
      final a = CallLogEntity(
        id: 'log-1', userId: 'u1', callType: CallType.missed,
        phoneNumber: 'x', occurredAt: DateTime.now(),
      );
      final b = CallLogEntity(
        id: 'log-2', userId: 'u1', callType: CallType.missed,
        phoneNumber: 'x', occurredAt: DateTime.now(),
      );
      expect(a == b, false);
    });
  });
}

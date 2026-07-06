import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_vault/features/sync/domain/entities/sync_engine_state.dart';
import 'package:guardian_vault/features/sync/domain/entities/sync_resource_type.dart';

void main() {
  group('SyncResourceType', () {
    test('round-trips through string', () {
      for (final t in SyncResourceType.values) {
        expect(SyncResourceTypeX.fromString(t.string), t);
      }
    });

    test('throws on unknown string', () {
      expect(() => SyncResourceTypeX.fromString('bogus'),
          throwsA(isA<ArgumentError>()));
    });
  });

  group('SyncEngineState', () {
    test('initial is idle with zero counts', () {
      final s = SyncEngineState.initial();
      expect(s.status, SyncEngineStatus.idle);
      expect(s.pendingCount, 0);
      expect(s.failedCount, 0);
      expect(s.processedThisRun, 0);
    });

    test('copyWith preserves unspecified fields', () {
      final s = SyncEngineState.initial().copyWith(
        status: SyncEngineStatus.running,
        pendingCount: 5,
      );
      expect(s.status, SyncEngineStatus.running);
      expect(s.pendingCount, 5);
      expect(s.failedCount, 0); // preserved
    });

    test('equality considers all fields', () {
      final a = SyncEngineState.initial().copyWith(processedThisRun: 3);
      final b = SyncEngineState.initial().copyWith(processedThisRun: 3);
      expect(a, b);
    });
  });
}

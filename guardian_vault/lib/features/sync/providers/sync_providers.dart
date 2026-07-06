/// Sync providers + engine state notifier.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../../devices/providers/device_providers.dart';
import '../../../../core/network/network_info.dart';
import '../../../calls/providers/call_log_providers.dart';
import '../../../contacts/providers/contact_providers.dart';
import '../../../location/providers/location_providers.dart';
import '../../../photos/providers/photo_providers.dart';
import '../../../videos/providers/video_providers.dart';
import 'data/repositories/sync_repository_impl.dart';
import 'domain/entities/sync_engine_state.dart';
import 'domain/entities/sync_resource_type.dart';
import 'domain/repositories/sync_repository.dart';
import 'domain/repositories/upload_worker.dart';
import 'domain/usecases/sync_usecases.dart';

/// All registered workers — one per resource type.
final workersProvider =
    Provider<Map<SyncResourceType, UploadWorker>>((ref) {
  return {
    SyncResourceType.photo: ref.watch(photoUploadWorkerProvider),
    SyncResourceType.video: ref.watch(videoUploadWorkerProvider),
    SyncResourceType.contact: ref.watch(contactUploadWorkerProvider),
    SyncResourceType.callLog: ref.watch(callLogUploadWorkerProvider),
    SyncResourceType.location: ref.watch(locationUploadWorkerProvider),
  };
});

final syncRepositoryProvider = FutureProvider<SyncRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return SyncRepositoryImpl(
    isar: isar,
    networkInfo: ref.watch(networkInfoProvider),
    workers: ref.watch(workersProvider),
  );
});

final enqueueUsecaseProvider = FutureProvider<EnqueueUsecase>((ref) async {
  return EnqueueUsecase(await ref.watch(syncRepositoryProvider.future));
});

final processQueueUsecaseProvider = FutureProvider<ProcessQueueUsecase>(
  (ref) async {
    return ProcessQueueUsecase(await ref.watch(syncRepositoryProvider.future));
  },
);

final queueStatsUsecaseProvider = FutureProvider<QueueStatsUsecase>(
  (ref) async {
    return QueueStatsUsecase(await ref.watch(syncRepositoryProvider.future));
  },
);

/// Helper: enqueue a photo (used by Phase 5 photo module, but defined here
/// so the contract is stable from Phase 4 onward).
Future<int?> enqueuePhoto(
  WidgetRef ref, {
  required String resourceType,
  required String payload,
  required int priority,
  String? hash,
}) async {
  final authState = ref.read(authStateProvider);
  final deviceState = ref.read(deviceStateProvider).valueOrNull;
  final userId = authState.maybeWhen(
    authenticated: (u) => u.id,
    orElse: () => '',
  );
  final deviceId = deviceState?.id ?? '';
  if (userId.isEmpty || deviceId.isEmpty) return null;

  final usecase = await ref.read(enqueueUsecaseProvider.future);
  final result = await usecase(
    userId: userId,
    deviceId: deviceId,
    resourceType: resourceType,
    payload: payload,
    priority: priority,
    hash: hash,
  );
  return result.fold((_) => null, (id) => id);
}

// --- Engine state ---

final syncEngineProvider =
    NotifierProvider<SyncEngineNotifier, SyncEngineState>(SyncEngineNotifier.new);

class SyncEngineNotifier extends Notifier<SyncEngineState> {
  Timer? _timer;
  StreamSubscription<bool>? _networkSub;

  @override
  SyncEngineState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _networkSub?.cancel();
    });

    // Auto-start when online.
    Future.microtask(() async {
      await _networkSub?.cancel();
      final networkInfo = ref.read(networkInfoProvider);
      _networkSub = networkInfo.onConnectivityChanged.listen((online) {
        if (online) {
          _scheduleRun();
        } else {
          state = state.copyWith(status: SyncEngineStatus.paused);
        }
      });
      if (await networkInfo.isConnected) {
        _scheduleRun();
      }
    });

    return SyncEngineState.initial();
  }

  /// Manually trigger a run.
  Future<void> runOnce() async {
    await _run();
  }

  /// Start a periodic timer (every 60s).
  void startPeriodic({Duration interval = const Duration(seconds: 60)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => _run());
  }

  void stopPeriodic() {
    _timer?.cancel();
    _timer = null;
  }

  void _scheduleRun() {
    Future.microtask(_run);
  }

  Future<void> _run() async {
    if (state.status == SyncEngineStatus.running) return;
    state = state.copyWith(status: SyncEngineStatus.running);

    try {
      final usecase = await ref.read(processQueueUsecaseProvider.future);
      final result = await usecase(maxItems: 50);
      final statsResult = await (await ref.read(queueStatsUsecaseProvider.future))();

      result.fold(
        (failure) {
          state = state.copyWith(
            status: SyncEngineStatus.error,
            lastError: failure.message,
            lastRunAt: DateTime.now(),
          );
        },
        (processed) {
          final stats = statsResult.getOrElse(() => (pending: 0, failed: 0, uploaded: 0));
          state = state.copyWith(
            status: SyncEngineStatus.idle,
            processedThisRun: processed,
            pendingCount: stats.pending,
            failedCount: stats.failed,
            lastRunAt: DateTime.now(),
          );
        },
      );
    } on Object catch (e, st) {
      state = state.copyWith(
        status: SyncEngineStatus.error,
        lastError: e.toString(),
        lastRunAt: DateTime.now(),
      );
    }
  }
}

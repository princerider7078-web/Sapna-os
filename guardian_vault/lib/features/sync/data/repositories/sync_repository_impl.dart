/// Sync repository implementation.
///
/// The sync engine. Coordinates:
///   - Isar queue (read pending items, mark progress)
///   - NetworkInfo (skip when offline)
///   - Per-resource-type workers (Photo/Video/Contact/CallLog/Location)
///   - Exponential backoff retry
///   - Duplicate detection (hash-based)
///   - Queue recovery on app start
///
/// PRD §17 — Background Sync Engine.
/// PRD §18 — Upload Queue System.
library;

import 'dart:convert';
import 'dart:math';

import 'package:fpdart/fpdart.dart';
import 'package:isar/isar.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/storage/isar_schemas/upload_queue_item.dart';
import '../../domain/entities/sync_resource_type.dart';
import '../../domain/repositories/sync_repository.dart';
import '../../domain/repositories/upload_worker.dart';

class SyncRepositoryImpl implements SyncRepository {
  SyncRepositoryImpl({
    required Isar isar,
    required NetworkInfo networkInfo,
    required Map<SyncResourceType, UploadWorker> workers,
  })  : _isar = isar,
        _networkInfo = networkInfo,
        _workers = workers;

  final Isar _isar;
  final NetworkInfo _networkInfo;
  final Map<SyncResourceType, UploadWorker> _workers;

  @override
  Future<Either<Failure, int>> enqueue({
    required String userId,
    required String deviceId,
    required String resourceType,
    required String payload,
    required int priority,
    String? hash,
  }) async {
    try {
      // Duplicate detection: if hash is provided and an item with the same
      // hash + resourceType already exists for this user, skip.
      if (hash != null) {
        final existing = await _isar.uploadQueueItems
            .where()
            .hashEqualTo(hash)
            .filter()
            .resourceTypeEqualTo(resourceType)
            .findAll();
        if (existing.any((e) =>
            e.userId == userId &&
            (e.status == UploadStatus.pending.name ||
             e.status == UploadStatus.uploading.name ||
             e.status == UploadStatus.uploaded.name ||
             e.status == UploadStatus.verified.name))) {
          AppLogger.d('SyncRepository.enqueue: duplicate skipped (hash=$hash)');
          return right(-1); // -1 indicates "skipped as duplicate"
        }
      }

      final item = UploadQueueItem(
        userId: userId,
        deviceId: deviceId,
        resourceType: resourceType,
        payload: payload,
        priority: priority,
        status: UploadStatus.pending.name,
        createdAt: DateTime.now(),
      )..hash = hash;

      await _isar.writeTxn(() async {
        await _isar.uploadQueueItems.put(item);
      });
      AppLogger.d('SyncRepository.enqueue: item=${item.id} type=$resourceType');
      return right(item.id);
    } on DatabaseException catch (e, st) {
      return left(ServerFailure(e.message, e, st));
    } on Object catch (e, st) {
      AppLogger.e('SyncRepository.enqueue failed', e, st);
      return left(UnknownFailure('Enqueue failed', e, st));
    }
  }

  @override
  Future<Either<Failure, List<UploadQueueItem>>> queue({String? status}) async {
    try {
      final query = _isar.uploadQueueItems.where();
      final items = status == null
          ? await query.findAll()
          : await query.statusEqualTo(status).findAll();
      // Sort: priority DESC, createdAt ASC.
      items.sort((a, b) {
        final p = b.priority.compareTo(a.priority);
        if (p != 0) return p;
        return a.createdAt.compareTo(b.createdAt);
      });
      return right(items);
    } on Object catch (e, st) {
      return left(UnknownFailure('Queue read failed', e, st));
    }
  }

  @override
  Future<Either<Failure, int>> processQueue({int maxItems = 50}) async {
    if (!await _networkInfo.isConnected) {
      AppLogger.d('SyncRepository.processQueue: offline, skipping');
      return right(0);
    }

    try {
      // Pick pending items + any retry_scheduled items whose nextRetryAt has passed.
      final now = DateTime.now();
      final candidates = await _isar.uploadQueueItems
          .where()
          .statusEqualTo(UploadStatus.pending.name)
          .findAll();

      // Include retry_scheduled items whose retry window has opened.
      final retryReady = await _isar.uploadQueueItems
          .where()
          .statusEqualTo(UploadStatus.retryScheduled.name)
          .filter()
          .nextRetryAtLessThan(now)
          .findAll();

      final all = [...candidates, ...retryReady];
      all.sort((a, b) {
        final p = b.priority.compareTo(a.priority);
        if (p != 0) return p;
        return a.createdAt.compareTo(b.createdAt);
      });

      final toProcess = all.take(maxItems).toList();
      var processed = 0;

      for (final item in toProcess) {
        // Mark as retry_scheduled → pending if needed.
        if (item.status == UploadStatus.retryScheduled.name) {
          await _updateStatus(item.id, UploadStatus.pending.name,
              clearNextRetry: true);
          item.status = UploadStatus.pending.name;
        }

        // Mark as uploading.
        await _isar.writeTxn(() async {
          item.status = UploadStatus.uploading.name;
          item.lastAttemptAt = now;
          item.attemptCount = item.attemptCount + 1;
          await _isar.uploadQueueItems.put(item);
        });

        // Pick worker.
        final type = SyncResourceTypeX.fromString(item.resourceType);
        final worker = _workers[type];
        if (worker == null) {
          await markFailed(item.id, 'No worker for type ${item.resourceType}');
          continue;
        }

        // Process.
        final result = await worker.process(
          userId: item.userId,
          deviceId: item.deviceId,
          payload: item.payload,
          hash: item.hash,
        );

        await result.fold(
          (failure) async {
            await markFailed(item.id, failure.message);
          },
          (remoteId) async {
            await markVerified(item.id, remoteId, item.storagePath ?? '');
            processed++;
          },
        );
      }

      AppLogger.i('SyncRepository.processQueue: $processed/${toProcess.length} done');
      return right(processed);
    } on Object catch (e, st) {
      AppLogger.e('SyncRepository.processQueue failed', e, st);
      return left(UnknownFailure('Process queue failed', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> markFailed(
    int itemId,
    String errorMessage,
  ) async {
    try {
      await _isar.writeTxn(() async {
        final item = await _isar.uploadQueueItems.get(itemId);
        if (item == null) return;
        item.lastErrorMessage = errorMessage;
        if (item.attemptCount >= item.maxAttempts) {
          item.status = UploadStatus.failed.name;
        } else {
          item.status = UploadStatus.retryScheduled.name;
          // Exponential backoff: 2^attempt * 1000ms + jitter.
          final backoffMs = (1 << item.attemptCount) * 1000 +
              Random().nextInt(500);
          item.nextRetryAt = DateTime.now().add(Duration(milliseconds: backoffMs));
        }
        item.lastAttemptAt = DateTime.now();
        await _isar.uploadQueueItems.put(item);
      });
      return right(unit);
    } on Object catch (e, st) {
      return left(UnknownFailure('markFailed failed', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> markVerified(
    int itemId,
    String remoteId,
    String storagePath,
  ) async {
    try {
      await _isar.writeTxn(() async {
        final item = await _isar.uploadQueueItems.get(itemId);
        if (item == null) return;
        item.status = UploadStatus.verified.name;
        item.remoteId = remoteId;
        item.storagePath = storagePath;
        await _isar.uploadQueueItems.put(item);
      });
      return right(unit);
    } on Object catch (e, st) {
      return left(UnknownFailure('markVerified failed', e, st));
    }
  }

  @override
  Future<Either<Failure, ({int pending, int failed, int uploaded})>> stats() async {
    try {
      final pending = await _isar.uploadQueueItems
          .where()
          .statusEqualTo(UploadStatus.pending.name)
          .count();
      final failed = await _isar.uploadQueueItems
          .where()
          .statusEqualTo(UploadStatus.failed.name)
          .count();
      final uploaded = await _isar.uploadQueueItems
          .where()
          .statusEqualTo(UploadStatus.verified.name)
          .count();
      return right((pending: pending, failed: failed, uploaded: uploaded));
    } on Object catch (e, st) {
      return left(UnknownFailure('stats failed', e, st));
    }
  }

  Future<void> _updateStatus(
    int itemId,
    String status, {
    bool clearNextRetry = false,
  }) async {
    await _isar.writeTxn(() async {
      final item = await _isar.uploadQueueItems.get(itemId);
      if (item == null) return;
      item.status = status;
      if (clearNextRetry) item.nextRetryAt = null;
      await _isar.uploadQueueItems.put(item);
    });
  }
}

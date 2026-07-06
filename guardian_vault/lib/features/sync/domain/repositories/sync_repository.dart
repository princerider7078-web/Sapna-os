/// Sync repository contract.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/storage/isar_schemas/upload_queue_item.dart';

abstract class SyncRepository {
  /// Enqueue a new upload item. Returns the created item's id.
  Future<Either<Failure, int>> enqueue({
    required String userId,
    required String deviceId,
    required String resourceType,
    required String payload,
    required int priority,
    String? hash,
  });

  /// Get all items in the queue (optionally filtered by status).
  Future<Either<Failure, List<UploadQueueItem>>> queue({String? status});

  /// Process the queue. Returns number of items successfully processed.
  Future<Either<Failure, int>> processQueue({int maxItems = 50});

  /// Mark an item as failed + schedule retry (with exponential backoff).
  Future<Either<Failure, Unit>> markFailed(
    int itemId,
    String errorMessage,
  );

  /// Mark an item as successfully uploaded.
  Future<Either<Failure, Unit>> markVerified(
    int itemId,
    String remoteId,
    String storagePath,
  );

  /// Get queue stats.
  Future<Either<Failure, ({int pending, int failed, int uploaded})>> stats();
}

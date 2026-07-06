/// Stub Photo upload worker.
///
/// Phase 5 will replace this with a real implementation that:
///   1. Reads the photo file path from payload
///   2. Uploads the file to Supabase Storage bucket 'photos'
///   3. Inserts a row into the 'photos' table with hash + storage path
///   4. Returns the new row's UUID
///
/// For Phase 4, we just log + return success so the queue processes.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../domain/entities/sync_resource_type.dart';
import '../../domain/repositories/upload_worker.dart';

class PhotoUploadWorker implements UploadWorker {
  @override
  SyncResourceType get resourceType => SyncResourceType.photo;

  @override
  Future<Either<Failure, String>> process({
    required String userId,
    required String deviceId,
    required String payload,
    String? hash,
  }) async {
    AppLogger.d('PhotoUploadWorker.process (stub): user=$userId hash=$hash');
    // TODO(Phase 5): real implementation.
    return right('stub-photo-${DateTime.now().millisecondsSinceEpoch}');
  }
}

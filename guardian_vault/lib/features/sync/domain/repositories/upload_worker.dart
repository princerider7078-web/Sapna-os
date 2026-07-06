/// Worker interface — one implementation per resource type.
///
/// Phase 4 ships the interface + a stub PhotoUploadWorker. Phases 5-9
/// add concrete workers for video / contact / call_log / location.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/sync_resource_type.dart';

abstract class UploadWorker {
  SyncResourceType get resourceType;

  /// Process a single queue item.
  ///
  /// [payload] is the JSON-encoded metadata from the queue item.
  /// Returns the Supabase row id (remoteId) on success.
  Future<Either<Failure, String>> process({
    required String userId,
    required String deviceId,
    required String payload,
    String? hash,
  });
}

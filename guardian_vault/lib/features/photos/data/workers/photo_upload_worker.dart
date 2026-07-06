/// Real Photo upload worker.
///
/// Plugs into the Phase 4 sync engine. Reads the queue payload, uploads
/// the file to Supabase Storage, inserts the metadata row, returns the
/// new row id.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../devices/providers/device_providers.dart';
import '../../data/datasources/photo_remote_data_source.dart';
import '../../domain/entities/sync_resource_type.dart';
import '../../domain/repositories/upload_worker.dart';
import '../../domain/usecases/photo_usecases.dart';

class PhotoUploadWorker implements UploadWorker {
  PhotoUploadWorker(this._remote);

  final PhotoRemoteDataSource _remote;

  @override
  SyncResourceType get resourceType => SyncResourceType.photo;

  @override
  Future<Either<Failure, String>> process({
    required String userId,
    required String deviceId,
    required String payload,
    String? hash,
  }) async {
    try {
      final p = PhotoUploadPayload.decode(payload);
      AppLogger.d('PhotoUploadWorker: uploading ${p.fileName} (${p.sizeBytes}B)');
      final rowId = await _remote.uploadAndInsert(
        userId: userId,
        deviceId: deviceId,
        localPath: p.localPath,
        fileName: p.fileName,
        sizeBytes: p.sizeBytes,
        mimeType: p.mimeType,
        capturedAt: p.capturedAt,
        hash: p.hash,
      );
      return right(rowId);
    } on Object catch (e, st) {
      AppLogger.e('PhotoUploadWorker failed', e, st);
      return left(UnknownFailure('Photo upload failed', e, st));
    }
  }
}

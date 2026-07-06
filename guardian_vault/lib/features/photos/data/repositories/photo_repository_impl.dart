/// Photo repository implementation.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../../sync/domain/entities/sync_resource_type.dart';
import '../../../sync/providers/sync_providers.dart';
import '../../domain/entities/photo_entity.dart';
import '../../domain/repositories/photo_repository.dart';
import '../../domain/usecases/photo_usecases.dart';
import '../datasources/photo_local_data_source.dart';
import '../datasources/photo_remote_data_source.dart';

class PhotoRepositoryImpl implements PhotoRepository {
  PhotoRepositoryImpl({
    required PhotoRemoteDataSource remote,
    required PhotoLocalDataSource local,
    required NetworkInfo networkInfo,
    required String Function() currentUserId,
    required String Function() currentDeviceId,
    required Future<int?> Function({
      required String resourceType,
      required String payload,
      required int priority,
      String? hash,
    }) enqueue,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo,
        _currentUserId = currentUserId,
        _currentDeviceId = currentDeviceId,
        _enqueue = enqueue;

  final PhotoRemoteDataSource _remote;
  final PhotoLocalDataSource _local;
  final NetworkInfo _networkInfo;
  final String Function() _currentUserId;
  final String Function() _currentDeviceId;
  final Future<int?> Function({
    required String resourceType,
    required String payload,
    required int priority,
    String? hash,
  }) _enqueue;

  @override
  Future<Either<Failure, int>> scanAndEnqueue() async {
    try {
      final userId = _currentUserId();
      final deviceId = _currentDeviceId();
      if (userId.isEmpty || deviceId.isEmpty) {
        return left(const UnknownFailure('Not authenticated / no device'));
      }

      final candidates = await _local.scanNewPhotos();
      var enqueued = 0;
      for (final c in candidates) {
        // Hash the file for dedup.
        final hash = await PhotoRemoteDataSource.fileHash(
          c['localPath'] as String,
        );

        final payload = PhotoUploadPayload(
          localPath: c['localPath'] as String,
          fileName: c['fileName'] as String,
          sizeBytes: c['sizeBytes'] as int,
          mimeType: c['mimeType'] as String,
          capturedAt: c['capturedAt'] as DateTime,
          hash: hash,
        ).encode();

        final id = await _enqueue(
          resourceType: SyncResourceType.photo.string,
          payload: payload,
          priority: 5,
          hash: hash,
        );
        if (id != null && id > 0) enqueued++;
      }
      AppLogger.i('PhotoRepository.scanAndEnqueue: $enqueued new items');
      return right(enqueued);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('PhotoRepository.scanAndEnqueue failed', e, st);
      return left(UnknownFailure('Photo scan failed', e, st));
    }
  }

  @override
  Future<Either<Failure, List<PhotoEntity>>> list({
    int limit = 50,
    int offset = 0,
  }) async {
    if (!await _networkInfo.isConnected) {
      return left(const NetworkFailure());
    }
    try {
      final userId = _currentUserId();
      final rows = await _remote.list(userId: userId, limit: limit, offset: offset);
      return right(rows.map(_rowToEntity).toList());
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      return left(UnknownFailure('List photos failed', e, st));
    }
  }

  @override
  Future<Either<Failure, PhotoEntity>> get(String id) async {
    try {
      final row = await _remote.get(id);
      return right(_rowToEntity(row));
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    try {
      await _remote.softDelete(id);
      return right(unit);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    }
  }

  @override
  Future<Either<Failure, String>> signedUrl(String storagePath) async {
    try {
      final url = await _remote.signedUrl(storagePath);
      return right(url);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    }
  }

  PhotoEntity _rowToEntity(Map<String, dynamic> row) => PhotoEntity(
        id: row['id'] as String,
        userId: row['user_id'] as String,
        deviceId: (row['device_id'] as String?) ?? '',
        fileName: row['file_name'] as String,
        sizeBytes: row['size_bytes'] as int,
        hash: row['hash'] as String,
        mimeType: row['mime_type'] as String,
        storagePath: row['storage_path'] as String,
        capturedAt: row['captured_at'] != null
            ? DateTime.tryParse(row['captured_at'] as String)
            : null,
        syncedAt: row['synced_at'] != null
            ? DateTime.tryParse(row['synced_at'] as String)
            : null,
        isDeleted: (row['is_deleted'] as bool?) ?? false,
      );
}

/// Video repository impl + upload worker.
library;

import 'package:crypto/crypto.dart';
import 'package:fpdart/fpdart.dart';
import 'dart:io';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../../sync/domain/entities/sync_resource_type.dart';
import '../../../sync/domain/repositories/upload_worker.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/repositories/video_repository.dart';
import '../../domain/usecases/video_usecases.dart';
import '../datasources/video_local_data_source.dart';
import '../datasources/video_remote_data_source.dart';

class VideoRepositoryImpl implements VideoRepository {
  VideoRepositoryImpl({
    required VideoRemoteDataSource remote,
    required VideoLocalDataSource local,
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

  final VideoRemoteDataSource _remote;
  final VideoLocalDataSource _local;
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
      final candidates = await _local.scanNewVideos();
      var enqueued = 0;
      for (final c in candidates) {
        final hash = _hashFile(c['localPath'] as String);
        final payload = VideoUploadPayload(
          localPath: c['localPath'] as String,
          fileName: c['fileName'] as String,
          sizeBytes: c['sizeBytes'] as int,
          mimeType: c['mimeType'] as String,
          durationSec: c['durationSec'] as int,
          capturedAt: c['capturedAt'] as DateTime,
          hash: hash,
        ).encode();
        final id = await _enqueue(
          resourceType: SyncResourceType.video.string,
          payload: payload,
          priority: 3, // lower than photos (larger files)
          hash: hash,
        );
        if (id != null && id > 0) enqueued++;
      }
      return right(enqueued);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      return left(UnknownFailure('Video scan failed', e, st));
    }
  }

  @override
  Future<Either<Failure, List<VideoEntity>>> list({
    int limit = 50,
    int offset = 0,
  }) async {
    if (!await _networkInfo.isConnected) return left(const NetworkFailure());
    try {
      final rows = await _remote.list(
        userId: _currentUserId(),
        limit: limit,
        offset: offset,
      );
      return right(rows.map(_rowToEntity).toList());
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    }
  }

  @override
  Future<Either<Failure, VideoEntity>> get(String id) async {
    try {
      final rows = await _remote.list(userId: _currentUserId(), limit: 100);
      final row = rows.firstWhere((r) => r['id'] == id);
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
      return right(await _remote.signedUrl(storagePath));
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    }
  }

  String _hashFile(String path) {
    // Synchronous hash for simplicity. Phase 12 will move to async stream hash
    // for very large files.
    final bytes = File(path).readAsBytesSync();
    return sha256.convert(bytes).toString();
  }

  VideoEntity _rowToEntity(Map<String, dynamic> r) => VideoEntity(
        id: r['id'] as String,
        userId: r['user_id'] as String,
        deviceId: (r['device_id'] as String?) ?? '',
        fileName: r['file_name'] as String,
        sizeBytes: r['size_bytes'] as int,
        hash: r['hash'] as String,
        mimeType: r['mime_type'] as String,
        storagePath: r['storage_path'] as String,
        durationSec: r['duration_sec'] as int?,
        capturedAt: DateTime.tryParse(r['captured_at'] as String? ?? ''),
        syncedAt: DateTime.tryParse(r['synced_at'] as String? ?? ''),
      );
}

class VideoUploadWorker implements UploadWorker {
  VideoUploadWorker(this._remote);
  final VideoRemoteDataSource _remote;

  @override
  SyncResourceType get resourceType => SyncResourceType.video;

  @override
  Future<Either<Failure, String>> process({
    required String userId,
    required String deviceId,
    required String payload,
    String? hash,
  }) async {
    try {
      final p = VideoUploadPayload.decode(payload);
      final rowId = await _remote.uploadAndInsert(
        userId: userId,
        deviceId: deviceId,
        localPath: p.localPath,
        fileName: p.fileName,
        sizeBytes: p.sizeBytes,
        mimeType: p.mimeType,
        durationSec: p.durationSec,
        capturedAt: p.capturedAt,
        hash: p.hash,
      );
      return right(rowId);
    } on Object catch (e, st) {
      AppLogger.e('VideoUploadWorker failed', e, st);
      return left(UnknownFailure('Video upload failed', e, st));
    }
  }
}

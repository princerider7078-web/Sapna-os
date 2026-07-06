/// Location repository impl + upload worker.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../sync/domain/entities/sync_resource_type.dart';
import '../../../sync/domain/repositories/upload_worker.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/usecases/location_usecases.dart';
import '../datasources/location_local_data_source.dart';
import '../datasources/location_remote_data_source.dart';

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl({
    required LocationRemoteDataSource remote,
    required LocationLocalDataSource local,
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
        _currentUserId = currentUserId,
        _currentDeviceId = currentDeviceId,
        _enqueue = enqueue;

  final LocationRemoteDataSource _remote;
  final LocationLocalDataSource _local;
  final String Function() _currentUserId;
  final String Function() _currentDeviceId;
  final Future<int?> Function({
    required String resourceType,
    required String payload,
    required int priority,
    String? hash,
  }) _enqueue;

  @override
  Future<Either<Failure, int>> captureAndEnqueue({String source = 'foreground'}) async {
    try {
      final capture = await _local.captureCurrent();
      final payload = LocationUploadPayload(
        latitude: capture['latitude'] as double,
        longitude: capture['longitude'] as double,
        capturedAt: capture['capturedAt'] as DateTime,
        accuracyM: capture['accuracyM'] as double?,
        altitudeM: capture['altitudeM'] as double?,
        speedMps: capture['speedMps'] as double?,
        headingDeg: capture['headingDeg'] as double?,
        source: source,
        hash: capture['hash'] as String,
      ).encode();
      final id = await _enqueue(
        resourceType: SyncResourceType.location.string,
        payload: payload,
        priority: 4,
        hash: capture['hash'] as String,
      );
      return right(id == null ? 0 : 1);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('LocationRepository.capture failed', e, st);
      return left(UnknownFailure('Location capture failed', e, st));
    }
  }

  @override
  Future<Either<Failure, List<LocationEntity>>> list({
    int limit = 200,
    int offset = 0,
  }) async {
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

  LocationEntity _rowToEntity(Map<String, dynamic> r) => LocationEntity(
        id: r['id'] as String,
        userId: r['user_id'] as String,
        latitude: (r['latitude'] as num).toDouble(),
        longitude: (r['longitude'] as num).toDouble(),
        capturedAt: DateTime.parse(r['captured_at'] as String),
        accuracyM: (r['accuracy_m'] as num?)?.toDouble(),
        altitudeM: (r['altitude_m'] as num?)?.toDouble(),
        speedMps: (r['speed_mps'] as num?)?.toDouble(),
        headingDeg: (r['heading_deg'] as num?)?.toDouble(),
        source: (r['source'] as String?) ?? 'foreground',
        hash: (r['hash'] as String?) ?? '',
        syncedAt: DateTime.tryParse(r['synced_at'] as String? ?? ''),
      );
}

class LocationUploadWorker implements UploadWorker {
  LocationUploadWorker(this._remote);
  final LocationRemoteDataSource _remote;

  @override
  SyncResourceType get resourceType => SyncResourceType.location;

  @override
  Future<Either<Failure, String>> process({
    required String userId,
    required String deviceId,
    required String payload,
    String? hash,
  }) async {
    try {
      final p = LocationUploadPayload.decode(payload);
      final rowId = await _remote.insert(
        userId: userId,
        deviceId: deviceId,
        latitude: p.latitude,
        longitude: p.longitude,
        capturedAt: p.capturedAt,
        accuracyM: p.accuracyM,
        altitudeM: p.altitudeM,
        speedMps: p.speedMps,
        headingDeg: p.headingDeg,
        source: p.source,
        hash: p.hash,
      );
      return right(rowId.isEmpty ? 'duplicate' : rowId);
    } on Object catch (e, st) {
      AppLogger.e('LocationUploadWorker failed', e, st);
      return left(UnknownFailure('Location upload failed', e, st));
    }
  }
}

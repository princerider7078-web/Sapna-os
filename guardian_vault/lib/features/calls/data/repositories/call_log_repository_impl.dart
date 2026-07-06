/// Call log repository impl + upload worker.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../../sync/domain/entities/sync_resource_type.dart';
import '../../../sync/domain/repositories/upload_worker.dart';
import '../../domain/entities/call_log_entity.dart';
import '../../domain/repositories/call_log_repository.dart';
import '../../domain/usecases/call_log_usecases.dart';
import '../datasources/call_log_local_data_source.dart';
import '../datasources/call_log_remote_data_source.dart';

class CallLogRepositoryImpl implements CallLogRepository {
  CallLogRepositoryImpl({
    required CallLogRemoteDataSource remote,
    required CallLogLocalDataSource local,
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

  final CallLogRemoteDataSource _remote;
  final CallLogLocalDataSource _local;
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
      final candidates = await _local.scan();
      var enqueued = 0;
      for (final c in candidates) {
        final payload = CallLogUploadPayload(
          callType: c['callType'] as String,
          phoneNumber: c['phoneNumber'] as String,
          occurredAt: c['occurredAt'] as DateTime,
          contactName: c['contactName'] as String?,
          durationSec: c['durationSec'] as int,
          hash: c['hash'] as String,
        ).encode();
        final id = await _enqueue(
          resourceType: SyncResourceType.callLog.string,
          payload: payload,
          priority: 6,
          hash: c['hash'] as String,
        );
        if (id != null && id > 0) enqueued++;
      }
      return right(enqueued);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      return left(UnknownFailure('Call log scan failed', e, st));
    }
  }

  @override
  Future<Either<Failure, List<CallLogEntity>>> list({
    int limit = 200,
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

  CallLogEntity _rowToEntity(Map<String, dynamic> r) => CallLogEntity(
        id: r['id'] as String,
        userId: r['user_id'] as String,
        callType: CallTypeX.fromString((r['call_type'] as String?) ?? 'missed'),
        phoneNumber: r['phone_number'] as String,
        occurredAt: DateTime.parse(r['occurred_at'] as String),
        contactName: r['contact_name'] as String?,
        durationSec: (r['duration_sec'] as num?)?.toInt() ?? 0,
        hash: (r['hash'] as String?) ?? '',
        syncedAt: DateTime.tryParse(r['synced_at'] as String? ?? ''),
      );
}

class CallLogUploadWorker implements UploadWorker {
  CallLogUploadWorker(this._remote);
  final CallLogRemoteDataSource _remote;

  @override
  SyncResourceType get resourceType => SyncResourceType.callLog;

  @override
  Future<Either<Failure, String>> process({
    required String userId,
    required String deviceId,
    required String payload,
    String? hash,
  }) async {
    try {
      final p = CallLogUploadPayload.decode(payload);
      final rowId = await _remote.insert(
        userId: userId,
        deviceId: deviceId,
        callType: p.callType,
        phoneNumber: p.phoneNumber,
        occurredAt: p.occurredAt,
        contactName: p.contactName,
        durationSec: p.durationSec,
        hash: p.hash,
      );
      // Empty rowId means duplicate — treat as success.
      return right(rowId.isEmpty ? 'duplicate' : rowId);
    } on Object catch (e, st) {
      AppLogger.e('CallLogUploadWorker failed', e, st);
      return left(UnknownFailure('Call log upload failed', e, st));
    }
  }
}

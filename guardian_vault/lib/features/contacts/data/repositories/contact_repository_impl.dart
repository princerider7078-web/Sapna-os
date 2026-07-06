/// Contact repository impl + upload worker.
library;

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../../sync/domain/entities/sync_resource_type.dart';
import '../../../sync/domain/repositories/upload_worker.dart';
import '../../domain/entities/contact_entity.dart';
import '../../domain/repositories/contact_repository.dart';
import '../../domain/usecases/contact_usecases.dart';
import '../datasources/contact_local_data_source.dart';
import '../datasources/contact_remote_data_source.dart';

class ContactRepositoryImpl implements ContactRepository {
  ContactRepositoryImpl({
    required ContactRemoteDataSource remote,
    required ContactLocalDataSource local,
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

  final ContactRemoteDataSource _remote;
  final ContactLocalDataSource _local;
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
      final candidates = await _local.scanContacts();
      var enqueued = 0;
      for (final c in candidates) {
        final payload = ContactUploadPayload(
          displayName: c['displayName'] as String,
          phoneNumbers: (c['phoneNumbers'] as List).cast<String>(),
          emails: (c['emails'] as List).cast<String>(),
          hash: c['hash'] as String,
        ).encode();
        final id = await _enqueue(
          resourceType: SyncResourceType.contact.string,
          payload: payload,
          priority: 7, // contacts are quick + high priority
          hash: c['hash'] as String,
        );
        if (id != null && id > 0) enqueued++;
      }
      return right(enqueued);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      return left(UnknownFailure('Contacts scan failed', e, st));
    }
  }

  @override
  Future<Either<Failure, List<ContactEntity>>> list({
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

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    try {
      await _remote.softDelete(id);
      return right(unit);
    } on AppException catch (e) {
      return left(UnknownFailure(e.message, e, StackTrace.current));
    }
  }

  ContactEntity _rowToEntity(Map<String, dynamic> r) => ContactEntity(
        id: r['id'] as String,
        userId: r['user_id'] as String,
        displayName: r['display_name'] as String,
        phoneNumbers: ((r['phone_numbers'] as List?) ?? []).cast<String>(),
        emails: ((r['emails'] as List?) ?? []).cast<String>(),
        hash: (r['hash'] as String?) ?? '',
        version: (r['version'] as int?) ?? 1,
        syncedAt: DateTime.tryParse(r['synced_at'] as String? ?? ''),
      );
}

class ContactUploadWorker implements UploadWorker {
  ContactUploadWorker(this._remote);
  final ContactRemoteDataSource _remote;

  @override
  SyncResourceType get resourceType => SyncResourceType.contact;

  @override
  Future<Either<Failure, String>> process({
    required String userId,
    required String deviceId,
    required String payload,
    String? hash,
  }) async {
    try {
      final p = ContactUploadPayload.decode(payload);
      final rowId = await _remote.upsertContact(
        userId: userId,
        deviceId: deviceId,
        displayName: p.displayName,
        phoneNumbers: p.phoneNumbers,
        emails: p.emails,
        hash: p.hash,
        version: p.version,
      );
      return right(rowId);
    } on Object catch (e, st) {
      AppLogger.e('ContactUploadWorker failed', e, st);
      return left(UnknownFailure('Contact upload failed', e, st));
    }
  }
}

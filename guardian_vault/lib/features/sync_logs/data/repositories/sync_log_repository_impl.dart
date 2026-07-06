/// Sync logs repository impl + provider wiring.
library;

import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../auth/providers/auth_state.dart';
import '../../domain/entities/sync_log_entity.dart';
import '../../domain/repositories/sync_log_repository.dart';

class SyncLogRepositoryImpl implements SyncLogRepository {
  SyncLogRepositoryImpl({
    required SupabaseClient client,
    required NetworkInfo networkInfo,
    required String Function() currentUserId,
  })  : _client = client,
        _networkInfo = networkInfo,
        _currentUserId = currentUserId;

  final SupabaseClient _client;
  final NetworkInfo _networkInfo;
  final String Function() _currentUserId;

  @override
  Future<Either<Failure, List<SyncLogEntity>>> list({
    int limit = 100,
    int offset = 0,
    String? activity,
    String? status,
    String? resourceType,
  }) async {
    if (!await _networkInfo.isConnected) return left(const NetworkFailure());
    try {
      var query = _client
          .from('sync_logs')
          .select()
          .eq('user_id', _currentUserId())
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      if (activity != null) query = query.eq('activity', activity);
      if (status != null) query = query.eq('status', status);
      if (resourceType != null) {
        query = query.eq('resource_type', resourceType);
      }
      final rows = await query;
      return right(rows.map(_rowToEntity).toList());
    } on PostgrestException catch (e) {
      return left(ServerFailure(e.message, e, StackTrace.current));
    } on Object catch (e, st) {
      AppLogger.e('SyncLogRepository.list failed', e, st);
      return left(UnknownFailure('Could not load sync logs', e, st));
    }
  }

  @override
  Future<Either<Failure, Unit>> insert(SyncLogEntity log) async {
    if (!await _networkInfo.isConnected) {
      // Best-effort: drop if offline (Phase 12 will batch these in Isar).
      return right(unit);
    }
    try {
      await _client.from('sync_logs').insert({
        'user_id': log.userId,
        'device_id': log.deviceId,
        'activity': log.activity,
        'resource_type': log.resourceType,
        'status': log.status,
        'details': log.details,
      });
      return right(unit);
    } on PostgrestException catch (e) {
      AppLogger.w('SyncLogRepository.insert Postgrest error', e);
      return right(unit); // best-effort
    } on Object catch (e, st) {
      AppLogger.e('SyncLogRepository.insert failed', e, st);
      return right(unit);
    }
  }

  SyncLogEntity _rowToEntity(Map<String, dynamic> r) => SyncLogEntity(
        id: r['id'] as String,
        userId: r['user_id'] as String,
        deviceId: r['device_id'] as String?,
        activity: r['activity'] as String,
        resourceType: r['resource_type'] as String?,
        status: r['status'] as String,
        details: r['details'] as Map<String, dynamic>?,
        createdAt: DateTime.parse(r['created_at'] as String),
      );
}

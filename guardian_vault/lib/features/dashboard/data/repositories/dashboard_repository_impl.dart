/// Dashboard repository impl.
///
/// Aggregates counts from Supabase (photos, videos, contacts, calls, locations)
/// and from Isar (upload queue). All counts are best-effort — if any single
/// source fails, the rest still load.
library;

import 'package:fpdart/fpdart.dart';
import 'package:isar/isar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/storage/isar_schemas/upload_queue_item.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({
    required SupabaseClient client,
    required Isar isar,
    required NetworkInfo networkInfo,
    required String Function() currentUserId,
  })  : _client = client,
        _isar = isar,
        _networkInfo = networkInfo,
        _currentUserId = currentUserId;

  final SupabaseClient _client;
  final Isar _isar;
  final NetworkInfo _networkInfo;
  final String Function() _currentUserId;

  @override
  Future<Either<Failure, DashboardStats>> fetchStats() async {
    final userId = _currentUserId();
    if (userId.isEmpty) return left(const UnknownFailure('Not authenticated'));

    int photoCount = 0, videoCount = 0, contactCount = 0;
    int callLogCount = 0, locationPointCount = 0;
    DateTime? lastSyncAt;
    int storageUsedBytes = 0;

    // Cloud counts — only if online.
    if (await _networkInfo.isConnected) {
      try {
        final results = await Future.wait([
          _client.from('photos').select('id').eq('user_id', userId).count(),
          _client.from('videos').select('id').eq('user_id', userId).count(),
          _client.from('contacts').select('id').eq('user_id', userId).count(),
          _client.from('call_logs').select('id').eq('user_id', userId).count(),
          _client.from('locations').select('id').eq('user_id', userId).count(),
        ]);
        photoCount = (results[0].count);
        videoCount = (results[1].count);
        contactCount = (results[2].count);
        callLogCount = (results[3].count);
        locationPointCount = (results[4].count);
      } on Object catch (e, st) {
        // Tables may not exist yet (Phase 5+ creates them). Best-effort.
        AppLogger.w('DashboardRepository: cloud counts failed', e, st);
      }

      try {
        final syncLogRow = await _client
            .from('sync_logs')
            .select('created_at')
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
        if (syncLogRow != null) {
          lastSyncAt = DateTime.tryParse(syncLogRow['created_at'] as String);
        }
      } on Object catch (e, st) {
        AppLogger.w('DashboardRepository: last sync fetch failed', e, st);
      }
    }

    // Local queue counts (always available).
    int pendingUploadCount = 0, failedUploadCount = 0;
    try {
      pendingUploadCount = await _isar.uploadQueueItems
          .where()
          .statusEqualTo(UploadStatus.pending.name)
          .count();
      failedUploadCount = await _isar.uploadQueueItems
          .where()
          .statusEqualTo(UploadStatus.failed.name)
          .count();
    } on Object catch (e, st) {
      AppLogger.w('DashboardRepository: queue counts failed', e, st);
    }

    return right(DashboardStats(
      photoCount: photoCount,
      videoCount: videoCount,
      contactCount: contactCount,
      callLogCount: callLogCount,
      locationPointCount: locationPointCount,
      pendingUploadCount: pendingUploadCount,
      failedUploadCount: failedUploadCount,
      lastSyncAt: lastSyncAt,
      storageUsedBytes: storageUsedBytes,
    ));
  }
}

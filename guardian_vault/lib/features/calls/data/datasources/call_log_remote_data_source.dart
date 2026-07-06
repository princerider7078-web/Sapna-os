/// Call log remote data source.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class CallLogRemoteDataSource {
  CallLogRemoteDataSource(this._client);
  final SupabaseClient _client;

  Future<String> insert({
    required String userId,
    required String deviceId,
    required String callType,
    required String phoneNumber,
    required DateTime occurredAt,
    String? contactName,
    required int durationSec,
    required String hash,
  }) async {
    try {
      final row = await _client.from('call_logs').insert({
        'user_id': userId,
        'device_id': deviceId,
        'call_type': callType,
        'phone_number': phoneNumber,
        'occurred_at': occurredAt.toUtc().toIso8601String(),
        'contact_name': contactName,
        'duration_sec': durationSec,
        'hash': hash,
        'synced_at': DateTime.now().toUtc().toIso8601String(),
      }).select().single();
      return row['id'] as String;
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        // unique violation — already uploaded; return empty string as no-op
        AppLogger.d('CallLogRemoteDataSource.insert: duplicate skipped');
        return '';
      }
      AppLogger.w('CallLogRemoteDataSource.insert Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('CallLogRemoteDataSource.insert unknown', e, st);
      throw UnknownException('Call log insert failed', e);
    }
  }

  Future<List<Map<String, dynamic>>> list({
    required String userId,
    int limit = 200,
    int offset = 0,
  }) async {
    try {
      return await _client
          .from('call_logs')
          .select()
          .eq('user_id', userId)
          .order('occurred_at', ascending: false)
          .range(offset, offset + limit - 1);
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }
}

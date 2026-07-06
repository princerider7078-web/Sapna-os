/// Location remote data source.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class LocationRemoteDataSource {
  LocationRemoteDataSource(this._client);
  final SupabaseClient _client;

  Future<String> insert({
    required String userId,
    required String deviceId,
    required double latitude,
    required double longitude,
    required DateTime capturedAt,
    double? accuracyM,
    double? altitudeM,
    double? speedMps,
    double? headingDeg,
    required String source,
    required String hash,
  }) async {
    try {
      final row = await _client.from('locations').insert({
        'user_id': userId,
        'device_id': deviceId,
        'latitude': latitude,
        'longitude': longitude,
        'captured_at': capturedAt.toUtc().toIso8601String(),
        'accuracy_m': accuracyM,
        'altitude_m': altitudeM,
        'speed_mps': speedMps,
        'heading_deg': headingDeg,
        'source': source,
        'hash': hash,
        'synced_at': DateTime.now().toUtc().toIso8601String(),
      }).select().single();
      return row['id'] as String;
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        return ''; // duplicate
      }
      AppLogger.w('LocationRemoteDataSource.insert Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('LocationRemoteDataSource.insert unknown', e, st);
      throw UnknownException('Location insert failed', e);
    }
  }

  Future<List<Map<String, dynamic>>> list({
    required String userId,
    int limit = 200,
    int offset = 0,
  }) async {
    try {
      return await _client
          .from('locations')
          .select()
          .eq('user_id', userId)
          .order('captured_at', ascending: false)
          .range(offset, offset + limit - 1);
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }
}

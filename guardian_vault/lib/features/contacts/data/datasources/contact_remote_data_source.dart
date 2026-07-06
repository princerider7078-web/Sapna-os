/// Contact remote data source.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class ContactRemoteDataSource {
  ContactRemoteDataSource(this._client);
  final SupabaseClient _client;

  /// Insert or update (upsert by user_id + hash). Returns row id.
  Future<String> upsertContact({
    required String userId,
    required String deviceId,
    required String displayName,
    required List<String> phoneNumbers,
    required List<String> emails,
    required String hash,
    int version = 1,
  }) async {
    try {
      // Try insert first. On conflict (user_id, hash), bump version.
      final row = await _client.from('contacts').upsert(
        {
          'user_id': userId,
          'device_id': deviceId,
          'display_name': displayName,
          'phone_numbers': phoneNumbers,
          'emails': emails,
          'hash': hash,
          'version': version,
          'synced_at': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'user_id,hash',
      ).select().single();
      return row['id'] as String;
    } on PostgrestException catch (e) {
      AppLogger.w('ContactRemoteDataSource.upsert Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('ContactRemoteDataSource.upsert unknown', e, st);
      throw UnknownException('Contact upsert failed', e);
    }
  }

  Future<List<Map<String, dynamic>>> list({
    required String userId,
    int limit = 200,
    int offset = 0,
  }) async {
    try {
      return await _client
          .from('contacts')
          .select()
          .eq('user_id', userId)
          .eq('is_deleted', false)
          .order('display_name', ascending: true)
          .range(offset, offset + limit - 1);
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }

  Future<void> softDelete(String id) async {
    try {
      await _client
          .from('contacts')
          .update({'is_deleted': true}).eq('id', id);
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }
}

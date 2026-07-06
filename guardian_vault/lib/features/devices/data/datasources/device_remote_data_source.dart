/// Remote device data source — talks to Supabase `devices` table.
library;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class DeviceRemoteDataSource {
  DeviceRemoteDataSource(this._client);
  final SupabaseClient _client;

  /// Insert a new device row. Returns the inserted row (with server-assigned id).
  Future<Map<String, dynamic>> insert({
    required String userId,
    required String deviceName,
    required AndroidDeviceInfo info,
  }) async {
    try {
      final payload = <String, dynamic>{
        'user_id': userId,
        'device_name': deviceName,
        'device_model': info.model,
        'os_version': info.version.release,
        'is_active': true,
        'last_seen_at': DateTime.now().toUtc().toIso8601String(),
      };
      final response = await _client
          .from('devices')
          .insert(payload)
          .select()
          .single();
      return response;
    } on PostgrestException catch (e) {
      AppLogger.w('DeviceRemoteDataSource.insert Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('DeviceRemoteDataSource.insert unknown error', e, st);
      throw UnknownException('Device registration failed', e);
    }
  }

  /// Fetch the active device row for [userId]. Returns null if none.
  Future<Map<String, dynamic>?> fetchActive(String userId) async {
    try {
      final response = await _client
          .from('devices')
          .select()
          .eq('user_id', userId)
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return response;
    } on PostgrestException catch (e) {
      AppLogger.w('DeviceRemoteDataSource.fetchActive Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('DeviceRemoteDataSource.fetchActive unknown error', e, st);
      throw UnknownException('Could not fetch device', e);
    }
  }

  /// Update last_seen_at for [deviceId].
  Future<void> heartbeat(String deviceId) async {
    try {
      await _client.from('devices').update({
        'last_seen_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', deviceId);
    } on PostgrestException catch (e) {
      AppLogger.w('DeviceRemoteDataSource.heartbeat Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('DeviceRemoteDataSource.heartbeat unknown error', e, st);
      throw UnknownException('Heartbeat failed', e);
    }
  }

  /// Mark a device as inactive.
  Future<void> deactivate(String deviceId) async {
    try {
      await _client
          .from('devices')
          .update({'is_active': false}).eq('id', deviceId);
    } on PostgrestException catch (e) {
      AppLogger.w('DeviceRemoteDataSource.deactivate Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('DeviceRemoteDataSource.deactivate unknown error', e, st);
      throw UnknownException('Could not deactivate device', e);
    }
  }
}

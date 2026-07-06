/// Video remote data source — uploads to 'videos' bucket.
///
/// Videos use chunked/resumable upload (large file support) — Phase 6
/// uses Supabase's standard upload. Phase 12 will swap to resumable
/// uploads for files > 50 MB.
library;

import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class VideoRemoteDataSource {
  VideoRemoteDataSource(this._client);
  final SupabaseClient _client;
  static const _bucket = 'videos';

  Future<String> uploadAndInsert({
    required String userId,
    required String deviceId,
    required String localPath,
    required String fileName,
    required int sizeBytes,
    required String mimeType,
    required int durationSec,
    required DateTime capturedAt,
    required String hash,
  }) async {
    final storagePath = 'users/$userId/videos/$hash-$fileName';
    try {
      final file = File(localPath);
      if (!await file.exists()) {
        throw UnknownException('Local file not found: $localPath');
      }
      await _client.storage.from(_bucket).upload(
            storagePath,
            file,
            fileOptions: FileOptions(contentType: mimeType, upsert: true),
          );
      final row = await _client.from('videos').insert({
        'user_id': userId,
        'device_id': deviceId,
        'file_name': fileName,
        'size_bytes': sizeBytes,
        'hash': hash,
        'mime_type': mimeType,
        'duration_sec': durationSec,
        'captured_at': capturedAt.toUtc().toIso8601String(),
        'storage_path': storagePath,
        'synced_at': DateTime.now().toUtc().toIso8601String(),
      }).select().single();
      return row['id'] as String;
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    } on StorageException catch (e) {
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('VideoRemoteDataSource.upload', e, st);
      throw UnknownException('Video upload failed', e);
    }
  }

  Future<List<Map<String, dynamic>>> list({
    required String userId,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      return await _client
          .from('videos')
          .select()
          .eq('user_id', userId)
          .eq('is_deleted', false)
          .order('captured_at', ascending: false)
          .range(offset, offset + limit - 1);
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }

  Future<void> softDelete(String id) async {
    try {
      await _client.from('videos').update({'is_deleted': true}).eq('id', id);
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }

  Future<String> signedUrl(String storagePath, {int expiresInSeconds = 3600}) async {
    try {
      return await _client.storage
          .from(_bucket)
          .createSignedUrl(storagePath, expiresInSeconds);
    } on StorageException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }
}

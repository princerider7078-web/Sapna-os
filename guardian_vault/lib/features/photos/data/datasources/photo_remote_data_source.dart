/// Photo remote data source — Supabase storage + table.
library;

import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class PhotoRemoteDataSource {
  PhotoRemoteDataSource(this._client);
  final SupabaseClient _client;

  static const _bucket = 'photos';

  /// Upload file + insert metadata row. Returns the new row id.
  Future<String> uploadAndInsert({
    required String userId,
    required String deviceId,
    required String localPath,
    required String fileName,
    required int sizeBytes,
    required String mimeType,
    required DateTime capturedAt,
    required String hash,
  }) async {
    final storagePath = 'users/$userId/photos/$hash-$fileName';
    try {
      // 1. Upload file to storage (upsert — hash makes path unique).
      final file = File(localPath);
      if (!await file.exists()) {
        throw UnknownException('Local file not found: $localPath');
      }
      await _client.storage.from(_bucket).upload(
            storagePath,
            file,
            fileOptions: FileOptions(
              contentType: mimeType,
              upsert: true,
            ),
          );

      // 2. Insert metadata row.
      final row = await _client.from('photos').insert({
        'user_id': userId,
        'device_id': deviceId,
        'file_name': fileName,
        'size_bytes': sizeBytes,
        'hash': hash,
        'mime_type': mimeType,
        'captured_at': capturedAt.toUtc().toIso8601String(),
        'storage_path': storagePath,
        'synced_at': DateTime.now().toUtc().toIso8601String(),
      }).select().single();
      return row['id'] as String;
    } on PostgrestException catch (e) {
      AppLogger.w('PhotoRemoteDataSource.upload Postgrest error', e);
      throw DatabaseException(e.message, e);
    } on StorageException catch (e) {
      AppLogger.w('PhotoRemoteDataSource.upload Storage error', e);
      throw DatabaseException(e.message, e);
    } on Object catch (e, st) {
      AppLogger.e('PhotoRemoteDataSource.upload unknown', e, st);
      throw UnknownException('Photo upload failed', e);
    }
  }

  /// Compute SHA-256 hash of a file.
  static Future<String> fileHash(String path) async {
    final file = File(path);
    final bytes = await file.readAsBytes();
    return sha256.convert(bytes).toString();
  }

  Future<List<Map<String, dynamic>>> list({
    required String userId,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final rows = await _client
          .from('photos')
          .select()
          .eq('user_id', userId)
          .eq('is_deleted', false)
          .order('captured_at', ascending: false)
          .range(offset, offset + limit - 1);
      return rows;
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }

  Future<Map<String, dynamic>> get(String id) async {
    try {
      return await _client.from('photos').select().eq('id', id).single();
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }

  Future<void> softDelete(String id) async {
    try {
      await _client
          .from('photos')
          .update({'is_deleted': true}).eq('id', id);
    } on PostgrestException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }

  Future<String> signedUrl(String storagePath, {int expiresInSeconds = 3600}) async {
    try {
      final url = await _client.storage.from(_bucket).createSignedUrl(
            storagePath,
            expiresInSeconds,
          );
      return url;
    } on StorageException catch (e) {
      throw DatabaseException(e.message, e);
    }
  }
}

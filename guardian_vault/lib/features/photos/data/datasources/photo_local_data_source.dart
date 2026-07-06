/// Photo local data source — scans the Android gallery for new photos.
///
/// Uses `photo_manager` (added in pubspec). Tracks last-scan timestamp in
/// shared_preferences so subsequent scans are incremental.
library;

import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class PhotoLocalDataSource {
  static const _kLastScanAt = 'gv.photos.last_scan_at';

  /// Returns a list of maps: {path, fileName, sizeBytes, mimeType, capturedAt, hash}
  ///
  /// Uses Directory listing of the gallery folder. Phase 5 uses a simple
  /// approach: scan DCIM/Camera. Phase 12 will replace with photo_manager
  /// for proper MediaStore access.
  Future<List<Map<String, dynamic>>> scanNewPhotos() async {
    try {
      final lastScanAt = await _getLastScanAt();
      final photos = <Map<String, dynamic>>[];

      // /storage/emulated/0/DCIM/Camera is the standard Android camera folder.
      // For Android 13+ with scoped storage, we'd use photo_manager instead.
      // Phase 5 ships a basic scan; Phase 12 hardens with photo_manager.
      final dirs = [
        '/storage/emulated/0/DCIM/Camera',
        '/storage/emulated/0/Pictures',
        '/storage/emulated/0/DCIM/Screenshots',
      ];

      for (final d in dirs) {
        final dir = Directory(d);
        if (!await dir.exists()) continue;
        await for (final entity in dir.list(recursive: false)) {
          if (entity is! File) continue;
          final path = entity.path;
          final ext = path.toLowerCase().split('.').last;
          if (!['jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'].contains(ext)) {
            continue;
          }
          final stat = await entity.stat();
          if (lastScanAt != null && stat.modified.isBefore(lastScanAt)) {
            continue; // already seen
          }
          final fileName = path.split('/').last;
          final mimeType = _mimeForExt(ext);
          photos.add({
            'localPath': path,
            'fileName': fileName,
            'sizeBytes': stat.size,
            'mimeType': mimeType,
            'capturedAt': stat.modified.toUtc(),
          });
        }
      }

      await _setLastScanAt(DateTime.now());
      AppLogger.i('PhotoLocalDataSource.scanNewPhotos: found ${photos.length} new');
      return photos;
    } on Object catch (e, st) {
      AppLogger.w('PhotoLocalDataSource.scanNewPhotos failed', e, st);
      throw UnknownException('Photo scan failed', e);
    }
  }

  Future<void> clearCheckpoint() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLastScanAt);
  }

  Future<DateTime?> _getLastScanAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kLastScanAt);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> _setLastScanAt(DateTime at) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastScanAt, at.toIso8601String());
  }

  String _mimeForExt(String ext) => switch (ext) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'webp' => 'image/webp',
        'heic' => 'image/heic',
        'heif' => 'image/heif',
        _ => 'application/octet-stream',
      };
}

/// Video local data source — scans DCIM for video files.
library;

import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/logger/app_logger.dart';

class VideoLocalDataSource {
  static const _kLastScanAt = 'gv.videos.last_scan_at';

  Future<List<Map<String, dynamic>>> scanNewVideos() async {
    try {
      final lastScanAt = await _getLastScanAt();
      final videos = <Map<String, dynamic>>[];

      final dirs = [
        '/storage/emulated/0/DCIM/Camera',
        '/storage/emulated/0/Movies',
      ];

      for (final d in dirs) {
        final dir = Directory(d);
        if (!await dir.exists()) continue;
        await for (final entity in dir.list(recursive: false)) {
          if (entity is! File) continue;
          final path = entity.path;
          final ext = path.toLowerCase().split('.').last;
          if (!['mp4', 'mov', '3gp', 'mkv'].contains(ext)) continue;
          final stat = await entity.stat();
          if (lastScanAt != null && stat.modified.isBefore(lastScanAt)) continue;
          final fileName = path.split('/').last;
          videos.add({
            'localPath': path,
            'fileName': fileName,
            'sizeBytes': stat.size,
            'mimeType': _mimeForExt(ext),
            'durationSec': 0, // Phase 12 will use video_player to extract
            'capturedAt': stat.modified.toUtc(),
          });
        }
      }

      await _setLastScanAt(DateTime.now());
      AppLogger.i('VideoLocalDataSource.scanNewVideos: ${videos.length} new');
      return videos;
    } on Object catch (e, st) {
      AppLogger.w('VideoLocalDataSource.scanNewVideos failed', e, st);
      throw UnknownException('Video scan failed', e);
    }
  }

  Future<DateTime?> _getLastScanAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kLastScanAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> _setLastScanAt(DateTime at) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastScanAt, at.toIso8601String());
  }

  String _mimeForExt(String ext) => switch (ext) {
        'mp4' => 'video/mp4',
        'mov' => 'video/quicktime',
        '3gp' => 'video/3gpp',
        'mkv' => 'video/x-matroska',
        _ => 'application/octet-stream',
      };
}

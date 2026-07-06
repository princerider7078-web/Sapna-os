/// Video entity.
library;

import 'package:equatable/equatable.dart';

class VideoEntity extends Equatable {
  const VideoEntity({
    required this.id,
    required this.userId,
    required this.deviceId,
    required this.fileName,
    required this.sizeBytes,
    required this.hash,
    required this.mimeType,
    required this.storagePath,
    this.durationSec,
    this.capturedAt,
    this.syncedAt,
    this.isDeleted = false,
  });

  final String id;
  final String userId;
  final String deviceId;
  final String fileName;
  final int sizeBytes;
  final String hash;
  final String mimeType;
  final String storagePath;
  final int? durationSec;
  final DateTime? capturedAt;
  final DateTime? syncedAt;
  final bool isDeleted;

  @override
  List<Object?> get props => [id, hash];
}

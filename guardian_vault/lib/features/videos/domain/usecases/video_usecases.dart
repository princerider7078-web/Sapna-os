import 'dart:convert';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/repositories/video_repository.dart';

class ScanAndEnqueueVideosUsecase {
  ScanAndEnqueueVideosUsecase(this._repo);
  final VideoRepository _repo;
  Future<Either<Failure, int>> call() => _repo.scanAndEnqueue();
}

class ListVideosUsecase {
  ListVideosUsecase(this._repo);
  final VideoRepository _repo;
  Future<Either<Failure, List<VideoEntity>>> call({
    int limit = 50,
    int offset = 0,
  }) =>
      _repo.list(limit: limit, offset: offset);
}

class DeleteVideoUsecase {
  DeleteVideoUsecase(this._repo);
  final VideoRepository _repo;
  Future<Either<Failure, Unit>> call(String id) => _repo.delete(id);
}

class VideoUploadPayload {
  VideoUploadPayload({
    required this.localPath,
    required this.fileName,
    required this.sizeBytes,
    required this.mimeType,
    required this.durationSec,
    required this.capturedAt,
    required this.hash,
  });
  final String localPath;
  final String fileName;
  final int sizeBytes;
  final String mimeType;
  final int durationSec;
  final DateTime capturedAt;
  final String hash;

  Map<String, dynamic> toJson() => {
        'local_path': localPath,
        'file_name': fileName,
        'size_bytes': sizeBytes,
        'mime_type': mimeType,
        'duration_sec': durationSec,
        'captured_at': capturedAt.toIso8601String(),
        'hash': hash,
      };

  String encode() => jsonEncode(toJson());
  static VideoUploadPayload decode(String s) =>
      VideoUploadPayload.fromJson(jsonDecode(s) as Map<String, dynamic>);

  factory VideoUploadPayload.fromJson(Map<String, dynamic> j) =>
      VideoUploadPayload(
        localPath: j['local_path'] as String,
        fileName: j['file_name'] as String,
        sizeBytes: j['size_bytes'] as int,
        mimeType: j['mime_type'] as String,
        durationSec: j['duration_sec'] as int,
        capturedAt: DateTime.parse(j['captured_at'] as String),
        hash: j['hash'] as String,
      );
}

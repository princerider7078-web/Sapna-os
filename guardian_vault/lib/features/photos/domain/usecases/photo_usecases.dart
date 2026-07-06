import 'dart:convert';

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/photo_entity.dart';
import '../../domain/repositories/photo_repository.dart';

class ScanAndEnqueuePhotosUsecase {
  ScanAndEnqueuePhotosUsecase(this._repo);
  final PhotoRepository _repo;
  Future<Either<Failure, int>> call() => _repo.scanAndEnqueue();
}

class ListPhotosUsecase {
  ListPhotosUsecase(this._repo);
  final PhotoRepository _repo;
  Future<Either<Failure, List<PhotoEntity>>> call({
    int limit = 50,
    int offset = 0,
  }) =>
      _repo.list(limit: limit, offset: offset);
}

class GetPhotoUsecase {
  GetPhotoUsecase(this._repo);
  final PhotoRepository _repo;
  Future<Either<Failure, PhotoEntity>> call(String id) => _repo.get(id);
}

class DeletePhotoUsecase {
  DeletePhotoUsecase(this._repo);
  final PhotoRepository _repo;
  Future<Either<Failure, Unit>> call(String id) => _repo.delete(id);
}

class PhotoSignedUrlUsecase {
  PhotoSignedUrlUsecase(this._repo);
  final PhotoRepository _repo;
  Future<Either<Failure, String>> call(String storagePath) =>
      _repo.signedUrl(storagePath);
}

/// Payload schema for the photo upload queue item.
class PhotoUploadPayload {
  PhotoUploadPayload({
    required this.localPath,
    required this.fileName,
    required this.sizeBytes,
    required this.mimeType,
    required this.capturedAt,
    required this.hash,
  });

  final String localPath;
  final String fileName;
  final int sizeBytes;
  final String mimeType;
  final DateTime capturedAt;
  final String hash;

  Map<String, dynamic> toJson() => {
        'local_path': localPath,
        'file_name': fileName,
        'size_bytes': sizeBytes,
        'mime_type': mimeType,
        'captured_at': capturedAt.toIso8601String(),
        'hash': hash,
      };

  static PhotoUploadPayload fromJson(Map<String, dynamic> j) =>
      PhotoUploadPayload(
        localPath: j['local_path'] as String,
        fileName: j['file_name'] as String,
        sizeBytes: j['size_bytes'] as int,
        mimeType: j['mime_type'] as String,
        capturedAt: DateTime.parse(j['captured_at'] as String),
        hash: j['hash'] as String,
      );

  String encode() => jsonEncode(toJson());
  static PhotoUploadPayload decode(String s) =>
      PhotoUploadPayload.fromJson(jsonDecode(s) as Map<String, dynamic>);
}

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/photo_entity.dart';

abstract class PhotoRepository {
  /// Scan gallery for new photos since last checkpoint and enqueue uploads.
  Future<Either<Failure, int>> scanAndEnqueue();

  /// List backed-up photos (paginated).
  Future<Either<Failure, List<PhotoEntity>>> list({
    int limit = 50,
    int offset = 0,
  });

  /// Get a single photo by id.
  Future<Either<Failure, PhotoEntity>> get(String id);

  /// Delete (tombstone) a photo.
  Future<Either<Failure, Unit>> delete(String id);

  /// Generate signed URL for download / preview.
  Future<Either<Failure, String>> signedUrl(String storagePath);
}

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/video_entity.dart';

abstract class VideoRepository {
  Future<Either<Failure, int>> scanAndEnqueue();
  Future<Either<Failure, List<VideoEntity>>> list({int limit = 50, int offset = 0});
  Future<Either<Failure, VideoEntity>> get(String id);
  Future<Either<Failure, Unit>> delete(String id);
  Future<Either<Failure, String>> signedUrl(String storagePath);
}

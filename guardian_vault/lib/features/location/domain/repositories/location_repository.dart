import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/location_entity.dart';

abstract class LocationRepository {
  /// Capture current location and enqueue.
  Future<Either<Failure, int>> captureAndEnqueue({String source = 'foreground'});

  /// List backed-up location points (paginated).
  Future<Either<Failure, List<LocationEntity>>> list({
    int limit = 200,
    int offset = 0,
  });
}

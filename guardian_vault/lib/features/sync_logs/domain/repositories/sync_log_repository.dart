import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sync_log_entity.dart';

abstract class SyncLogRepository {
  Future<Either<Failure, List<SyncLogEntity>>> list({
    int limit = 100,
    int offset = 0,
    String? activity,
    String? status,
    String? resourceType,
  });

  Future<Either<Failure, Unit>> insert(SyncLogEntity log);
}

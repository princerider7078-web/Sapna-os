import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sync_log_entity.dart';
import '../../domain/repositories/sync_log_repository.dart';

class ListSyncLogsUsecase {
  ListSyncLogsUsecase(this._repo);
  final SyncLogRepository _repo;
  Future<Either<Failure, List<SyncLogEntity>>> call({
    int limit = 100,
    int offset = 0,
    String? activity,
    String? status,
    String? resourceType,
  }) =>
      _repo.list(
        limit: limit,
        offset: offset,
        activity: activity,
        status: status,
        resourceType: resourceType,
      );
}

class InsertSyncLogUsecase {
  InsertSyncLogUsecase(this._repo);
  final SyncLogRepository _repo;
  Future<Either<Failure, Unit>> call(SyncLogEntity l) => _repo.insert(l);
}

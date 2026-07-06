import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/sync_repository.dart';

class EnqueueUsecase {
  EnqueueUsecase(this._repo);
  final SyncRepository _repo;

  Future<Either<Failure, int>> call({
    required String userId,
    required String deviceId,
    required String resourceType,
    required String payload,
    required int priority,
    String? hash,
  }) {
    return _repo.enqueue(
      userId: userId,
      deviceId: deviceId,
      resourceType: resourceType,
      payload: payload,
      priority: priority,
      hash: hash,
    );
  }
}

class ProcessQueueUsecase {
  ProcessQueueUsecase(this._repo);
  final SyncRepository _repo;

  Future<Either<Failure, int>> call({int maxItems = 50}) =>
      _repo.processQueue(maxItems: maxItems);
}

class QueueStatsUsecase {
  QueueStatsUsecase(this._repo);
  final SyncRepository _repo;

  Future<Either<Failure, ({int pending, int failed, int uploaded})>> call() =>
      _repo.stats();
}

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

class FetchDashboardStatsUsecase {
  FetchDashboardStatsUsecase(this._repo);
  final DashboardRepository _repo;
  Future<Either<Failure, DashboardStats>> call() => _repo.fetchStats();
}

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/call_log_entity.dart';

abstract class CallLogRepository {
  Future<Either<Failure, int>> scanAndEnqueue();
  Future<Either<Failure, List<CallLogEntity>>> list({int limit = 200, int offset = 0});
}

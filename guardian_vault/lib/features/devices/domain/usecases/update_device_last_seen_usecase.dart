import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/device_repository.dart';

class UpdateDeviceLastSeenUsecase {
  UpdateDeviceLastSeenUsecase(this._repo);
  final DeviceRepository _repo;

  Future<Either<Failure, Unit>> call() => _repo.heartbeat();
}

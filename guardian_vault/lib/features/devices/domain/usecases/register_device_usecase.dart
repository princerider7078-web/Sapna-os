import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/device_entity.dart';
import '../../domain/repositories/device_repository.dart';

class RegisterDeviceUsecase {
  RegisterDeviceUsecase(this._repo);
  final DeviceRepository _repo;

  Future<Either<Failure, DeviceEntity>> call() => _repo.register();
}

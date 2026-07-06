import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';

class GetSettingsUsecase {
  GetSettingsUsecase(this._repo);
  final SettingsRepository _repo;
  Future<Either<Failure, SettingsEntity>> call() => _repo.get();
}

class UpdateSettingsUsecase {
  UpdateSettingsUsecase(this._repo);
  final SettingsRepository _repo;
  Future<Either<Failure, SettingsEntity>> call(SettingsEntity s) =>
      _repo.update(s);
}

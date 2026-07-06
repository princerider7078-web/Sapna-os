import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/contact_entity.dart';

abstract class ContactRepository {
  Future<Either<Failure, int>> scanAndEnqueue();
  Future<Either<Failure, List<ContactEntity>>> list({int limit = 200, int offset = 0});
  Future<Either<Failure, Unit>> delete(String id);
}

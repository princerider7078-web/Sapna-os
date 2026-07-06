import 'dart:convert';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/contact_entity.dart';
import '../../domain/repositories/contact_repository.dart';

class ScanAndEnqueueContactsUsecase {
  ScanAndEnqueueContactsUsecase(this._repo);
  final ContactRepository _repo;
  Future<Either<Failure, int>> call() => _repo.scanAndEnqueue();
}

class ListContactsUsecase {
  ListContactsUsecase(this._repo);
  final ContactRepository _repo;
  Future<Either<Failure, List<ContactEntity>>> call({
    int limit = 200,
    int offset = 0,
  }) =>
      _repo.list(limit: limit, offset: offset);
}

class DeleteContactUsecase {
  DeleteContactUsecase(this._repo);
  final ContactRepository _repo;
  Future<Either<Failure, Unit>> call(String id) => _repo.delete(id);
}

class ContactUploadPayload {
  ContactUploadPayload({
    required this.displayName,
    required this.phoneNumbers,
    required this.emails,
    required this.hash,
    this.version = 1,
  });
  final String displayName;
  final List<String> phoneNumbers;
  final List<String> emails;
  final String hash;
  final int version;

  Map<String, dynamic> toJson() => {
        'display_name': displayName,
        'phone_numbers': phoneNumbers,
        'emails': emails,
        'hash': hash,
        'version': version,
      };
  String encode() => jsonEncode(toJson());
  static ContactUploadPayload decode(String s) =>
      ContactUploadPayload.fromJson(jsonDecode(s) as Map<String, dynamic>);
  factory ContactUploadPayload.fromJson(Map<String, dynamic> j) =>
      ContactUploadPayload(
        displayName: j['display_name'] as String,
        phoneNumbers: (j['phone_numbers'] as List).cast<String>(),
        emails: (j['emails'] as List).cast<String>(),
        hash: j['hash'] as String,
        version: j['version'] as int? ?? 1,
      );
}

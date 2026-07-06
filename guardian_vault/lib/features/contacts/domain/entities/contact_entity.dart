/// Contact entity.
library;

import 'package:equatable/equatable.dart';

class ContactEntity extends Equatable {
  const ContactEntity({
    required this.id,
    required this.userId,
    required this.displayName,
    this.phoneNumbers = const [],
    this.emails = const [],
    this.hash = '',
    this.version = 1,
    this.syncedAt,
    this.isDeleted = false,
  });

  final String id;
  final String userId;
  final String displayName;
  final List<String> phoneNumbers;
  final List<String> emails;
  final String hash;
  final int version;
  final DateTime? syncedAt;
  final bool isDeleted;

  @override
  List<Object?> get props => [id, hash, version];
}

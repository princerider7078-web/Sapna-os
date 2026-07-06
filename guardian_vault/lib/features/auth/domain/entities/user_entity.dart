/// Domain entity for a registered user.
///
/// Pure Dart, no Supabase / Isar dependencies. The data layer maps between
/// this and Supabase's `User` object.
library;

import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    this.displayName,
    this.isAdmin = false,
    this.emailConfirmed = false,
    this.createdAt,
  });

  final String id;
  final String email;
  final String? displayName;
  final bool isAdmin;
  final bool emailConfirmed;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        isAdmin,
        emailConfirmed,
        createdAt,
      ];

  UserEntity copyWith({
    String? id,
    String? email,
    String? displayName,
    bool? isAdmin,
    bool? emailConfirmed,
    DateTime? createdAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isAdmin: isAdmin ?? this.isAdmin,
      emailConfirmed: emailConfirmed ?? this.emailConfirmed,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

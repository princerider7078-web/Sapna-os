/// Data-layer model for an auth session.
///
/// Used to convert between Supabase `Session` / `User` objects and our
/// domain [UserEntity]. Keeps Supabase types out of the domain layer.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/user_entity.dart';

class AuthSessionModel {
  const AuthSessionModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final UserEntity user;

  /// Map a Supabase [Session] to our model.
  factory AuthSessionModel.fromSupabase(Session session) {
    return AuthSessionModel(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      expiresIn: session.expiresIn,
      user: UserEntityMapper.fromSupabase(session.user),
    );
  }
}

/// Maps Supabase `User` -> our [UserEntity].
extension UserEntityMapper on UserEntity {
  static UserEntity fromSupabase(User user) {
    return UserEntity(
      id: user.id,
      email: user.email ?? '',
      displayName: (user.userMetadata?['display_name'] as String?) ??
          (user.email?.split('@').firstOrNull ?? ''),
      emailConfirmed: user.emailConfirmedAt != null,
      createdAt: user.createdAt.isNotEmpty
          ? DateTime.tryParse(user.createdAt)
          : null,
      // `is_admin` lives in the `profiles` table, not on auth.users.
      // Fetched separately by the repository after auth completes.
      isAdmin: false,
    );
  }
}

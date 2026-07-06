/// Common validators used by auth + later features.
library;

import 'package:fpdart/fpdart.dart';

class Validators {
  Validators._();

  /// RFC 5322 simplified email regex.
  static final _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*$",
  );

  static Either<String, String> email(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return left('Email is required');
    if (!_emailRegex.hasMatch(trimmed)) return left('Enter a valid email');
    return right(trimmed);
  }

  /// Password rules (PRD §10 — strong password required):
  /// - min 8 chars
  /// - at least 1 letter
  /// - at least 1 digit
  static Either<String, String> password(String input) {
    if (input.isEmpty) return left('Password is required');
    if (input.length < 8) return left('Use at least 8 characters');
    if (!RegExp(r'[A-Za-z]').hasMatch(input)) {
      return left('Include at least one letter');
    }
    if (!RegExp(r'[0-9]').hasMatch(input)) {
      return left('Include at least one number');
    }
    return right(input);
  }

  /// Display name: 1–50 chars.
  static Either<String, String> displayName(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return left('Name is required');
    if (trimmed.length > 50) return left('Name is too long (max 50)');
    return right(trimmed);
  }
}

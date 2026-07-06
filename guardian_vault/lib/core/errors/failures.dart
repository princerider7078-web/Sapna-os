/// Error taxonomy for Guardian Vault.
///
/// Every layer returns either a value or a [Failure]. UI pattern-matches
/// on the concrete subtype to render appropriate messages. No stringly-typed
/// errors, no exceptions leaking to widgets.
library;

import 'package:equatable/equatable.dart';

/// Base class for all domain-level errors.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.cause, this.stackTrace});

  /// User-friendly message.
  final String message;

  /// Original error, if any. Kept for logging only — never shown to user.
  final Object? cause;

  /// Stack trace, if any.
  final StackTrace? stackTrace;

  @override
  List<Object?> get props => [message, cause];
}

// --- Auth failures (Phase 1) ---

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure([String? message])
      : super(message ?? 'Invalid email or password.');
}

class EmailAlreadyInUseFailure extends Failure {
  const EmailAlreadyInUseFailure([String? message])
      : super(message ?? 'This email is already registered.');
}

class WeakPasswordFailure extends Failure {
  const WeakPasswordFailure([String? message])
      : super(message ?? 'Password is too weak. Use at least 8 characters.');
}

class InvalidEmailFailure extends Failure {
  const InvalidEmailFailure([String? message])
      : super(message ?? 'Please enter a valid email address.');
}

class EmailNotConfirmedFailure extends Failure {
  const EmailNotConfirmedFailure([String? message])
      : super(message ?? 'Please verify your email before logging in.');
}

class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure([String? message])
      : super(message ?? 'Your session has expired. Please log in again.');
}

class PasswordResetFailure extends Failure {
  const PasswordResetFailure([String? message])
      : super(message ?? 'Could not send password reset email.');
}

// --- Network / infra failures ---

class NetworkFailure extends Failure {
  const NetworkFailure([String? message])
      : super(message ?? 'No internet connection. Please try again later.');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([String? message])
      : super(message ?? 'The request took too long. Please try again.');
}

class ServerFailure extends Failure {
  const ServerFailure([String? message, Object? cause, StackTrace? stackTrace])
      : super(
          message ?? 'Server error. Please try again later.',
          cause: cause,
          stackTrace: stackTrace,
        );
}

class UnknownFailure extends Failure {
  const UnknownFailure([String? message, Object? cause, StackTrace? stackTrace])
      : super(
          message ?? 'Something went wrong. Please try again.',
          cause: cause,
          stackTrace: stackTrace,
        );
}

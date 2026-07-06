/// Internal exceptions thrown by data sources / repositories.
///
/// These are caught at the repository boundary and converted into [Failure]
/// objects via the `FailureMapper`. UI never sees these.
library;

/// Base class for all internal exceptions.
sealed class AppException implements Exception {
  const AppException(this.message, [this.cause]);
  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

class AuthException extends AppException {
  const AuthException(super.message, [super.cause]);
}

class NetworkException extends AppException {
  const NetworkException(super.message, [super.cause]);
}

class StorageException extends AppException {
  const StorageException(super.message, [super.cause]);
}

class DatabaseException extends AppException {
  const DatabaseException(super.message, [super.cause]);
}

class TimeoutException extends AppException {
  const TimeoutException(super.message, [super.cause]);
}

class UnknownException extends AppException {
  const UnknownException(super.message, [super.cause]);
}

/// Errors returned by repositories, so the UI never sees raw exceptions.
sealed class Failure {
  final String message;

  const Failure(this.message);

  @override
  String toString() => '$runtimeType($message)';
}

/// The server could not be reached (no connection, timeout, wrong host).
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// The server answered with an error status.
class ServerFailure extends Failure {
  final int? statusCode;

  /// The explanation the server put in its response, if any.
  final String? serverMessage;

  const ServerFailure(super.message, {this.statusCode, this.serverMessage});
}

/// The saved login is missing or no longer valid.
class AuthorizationFailure extends Failure {
  const AuthorizationFailure(super.message);
}

/// The response could not be read.
class ParsingFailure extends Failure {
  const ParsingFailure(super.message);
}

/// The local database failed.
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}

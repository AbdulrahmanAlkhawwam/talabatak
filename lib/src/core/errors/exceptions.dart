/// Exceptions thrown by data sources. Repositories turn them into failures.
sealed class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => '$runtimeType($message)';
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class ServerException extends AppException {
  final int? statusCode;
  final String? serverMessage;

  const ServerException(super.message, {this.statusCode, this.serverMessage});
}

class AuthorizationException extends AppException {
  const AuthorizationException(super.message);
}

class ParsingException extends AppException {
  const ParsingException(super.message);
}

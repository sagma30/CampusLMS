/// Base class for API exceptions.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Thrown when session has expired or authentication token is missing/invalid (401).
class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Session expired. Please sign in again.'])
      : super(statusCode: 401);
}

/// Thrown when credentials (identifier or password) are incorrect (401).
class InvalidCredentialsException extends UnauthorizedException {
  const InvalidCredentialsException([super.message = 'Incorrect ID or password. Please try again.']);
}

/// Thrown when access to the requested resource is forbidden (403).
class ForbiddenException extends ApiException {
  const ForbiddenException([super.message = 'Access denied. You do not have permission to view this resource.'])
      : super(statusCode: 403);
}

/// Thrown when the account is deactivated (403).
class AccountDeactivatedException extends ForbiddenException {
  const AccountDeactivatedException([super.message = 'Account is deactivated. Contact administration.']);
}

/// Thrown when request validation fails (400).
class BadRequestException extends ApiException {
  const BadRequestException([super.message = 'Invalid request parameters.'])
      : super(statusCode: 400);
}

/// Thrown when a business conflict occurs (409), such as an expired 7-day correction window.
class ConflictException extends ApiException {
  const ConflictException([super.message = 'Operation could not be completed due to a conflict.'])
      : super(statusCode: 409);
}

/// Thrown when the requested resource is not found (404).
class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Resource not found.'])
      : super(statusCode: 404);
}

/// Thrown when the server returns a 5xx error or unexpected error status.
class ServerException extends ApiException {
  const ServerException([super.message = 'Server error. Please try again later.', int? statusCode = 500])
      : super(statusCode: statusCode);
}

/// Thrown when a network failure, socket timeout, or connection error occurs.
class NetworkException extends ApiException {
  const NetworkException([super.message = 'Unable to connect to server. Please check your network connection.']);
}

/// Thrown when the server response cannot be parsed or lacks required fields.
class MalformedResponseException extends ApiException {
  const MalformedResponseException([super.message = 'Invalid response received from server.']);
}

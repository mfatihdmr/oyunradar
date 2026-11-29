sealed class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.detail});

  final String message;
  final int? statusCode;
  final String? detail;

  bool get isRetryable =>
      statusCode == null ||
      statusCode == 429 ||
      (statusCode != null && statusCode! >= 500 && statusCode! <= 599);

  @override
  String toString() => '$runtimeType($statusCode): $message';
}

class NetworkException extends ApiException {
  const NetworkException([super.message = 'network']);
}

class ApiTimeoutException extends ApiException {
  const ApiTimeoutException() : super('timeout');
}

class RateLimitedException extends ApiException {
  const RateLimitedException({this.retryAfterSeconds})
      : super('rate_limited', statusCode: 429);

  final int? retryAfterSeconds;
}

class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'not_found'])
      : super(statusCode: 404);
}

class ServerException extends ApiException {
  const ServerException(super.message, int statusCode)
      : super(statusCode: statusCode);
}

class AuthException extends ApiException {
  const AuthException([super.message = 'auth_failed'])
      : super(statusCode: 401);
}

class BackendNotConfiguredException extends ApiException {
  const BackendNotConfiguredException() : super('backend_not_configured');
}

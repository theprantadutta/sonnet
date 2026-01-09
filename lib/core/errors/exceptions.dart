/// Custom exceptions for the Sonnet app.
///
/// These exceptions are thrown by data sources and caught by repositories.
library;

/// Base exception class for all app exceptions.
abstract class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Exception thrown when there is a server error.
class ServerException extends AppException {
  const ServerException([String message = 'Server error occurred'])
      : super(message);

  factory ServerException.fromStatusCode(int statusCode) {
    switch (statusCode) {
      case 400:
        return const ServerException('Bad request');
      case 401:
        return const ServerException('Unauthorized');
      case 403:
        return const ServerException('Forbidden');
      case 404:
        return const ServerException('Not found');
      case 429:
        return const ServerException('Too many requests. Please try again later.');
      case 500:
        return const ServerException('Internal server error');
      case 502:
        return const ServerException('Bad gateway');
      case 503:
        return const ServerException('Service unavailable');
      default:
        return ServerException('Server error: $statusCode');
    }
  }
}

/// Exception thrown when there is a network/connectivity error.
class NetworkException extends AppException {
  const NetworkException([String message = 'Network error occurred'])
      : super(message);
}

/// Exception thrown when there is a cache error.
class CacheException extends AppException {
  const CacheException([String message = 'Cache error occurred'])
      : super(message);
}

/// Exception thrown when authentication fails.
class AuthException extends AppException {
  const AuthException([String message = 'Authentication failed'])
      : super(message);
}

/// Exception thrown when token is expired.
class TokenExpiredException extends AuthException {
  const TokenExpiredException([String message = 'Token expired'])
      : super(message);
}

/// Exception thrown when token refresh fails.
class TokenRefreshException extends AuthException {
  const TokenRefreshException([String message = 'Token refresh failed'])
      : super(message);
}

/// Exception thrown when the user is not authenticated.
class UnauthenticatedException extends AuthException {
  const UnauthenticatedException([String message = 'User not authenticated'])
      : super(message);
}

/// Exception thrown when parsing/format errors occur.
class FormatException extends AppException {
  const FormatException([String message = 'Invalid format'])
      : super(message);
}

/// Exception thrown when a resource is not found.
class NotFoundException extends AppException {
  const NotFoundException([String message = 'Resource not found'])
      : super(message);
}

/// Exception thrown when rate limit is exceeded.
class RateLimitException extends AppException {
  const RateLimitException([
    String message = 'Rate limit exceeded. Please try again later.',
  ]) : super(message);
}

/// Exception for Spotify-specific errors.
class SpotifyApiException extends AppException {
  const SpotifyApiException(super.message, {this.statusCode});
  final int? statusCode;

  factory SpotifyApiException.fromResponse(int statusCode, String? message) {
    final defaultMessage = switch (statusCode) {
      400 => 'Invalid request to Spotify API',
      401 => 'Spotify authentication required',
      403 => 'Spotify access forbidden',
      404 => 'Content not found on Spotify',
      429 => 'Spotify rate limit exceeded',
      500 => 'Spotify server error',
      _ => message ?? 'Spotify API error',
    };
    return SpotifyApiException(defaultMessage, statusCode: statusCode);
  }
}

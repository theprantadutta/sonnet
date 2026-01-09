import 'package:equatable/equatable.dart';

/// Base failure class for handling errors in the domain layer.
///
/// Uses the Either type from dartz to represent success/failure states.
/// Failures are returned by repositories instead of throwing exceptions.
abstract class Failure extends Equatable {
  const Failure({this.message = 'An error occurred'});
  final String message;

  @override
  List<Object?> get props => [message];
}

/// Failure due to server errors (5xx, network issues, etc.)
class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Server error occurred'});
}

/// Failure due to network connectivity issues.
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
  });
}

/// Failure due to cache errors.
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache error occurred'});
}

/// Failure due to authentication errors.
class AuthFailure extends Failure {
  const AuthFailure({super.message = 'Authentication failed'});
}

/// Failure when token expires and needs refresh.
class TokenExpiredFailure extends AuthFailure {
  const TokenExpiredFailure({super.message = 'Session expired. Please login again.'});
}

/// Failure when user is not authenticated.
class UnauthenticatedFailure extends AuthFailure {
  const UnauthenticatedFailure({super.message = 'Please login to continue'});
}

/// Failure when a resource is not found.
class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Content not found'});
}

/// Failure when input validation fails.
class ValidationFailure extends Failure {
  const ValidationFailure({super.message = 'Invalid input'});
}

/// Failure when rate limit is exceeded.
class RateLimitFailure extends Failure {
  const RateLimitFailure({
    super.message = 'Too many requests. Please try again later.',
  });
}

/// Failure for Spotify-specific errors.
class SpotifyFailure extends Failure {
  const SpotifyFailure({
    super.message = 'Spotify error occurred',
    this.statusCode,
  });
  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Failure for unexpected errors.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.message = 'An unexpected error occurred'});
}

/// Extension to convert failures to user-friendly messages.
extension FailureMessage on Failure {
  String get userMessage {
    return switch (this) {
      NetworkFailure() => 'No internet connection. Please check your network.',
      ServerFailure() => 'Server error. Please try again later.',
      TokenExpiredFailure() => 'Session expired. Please login again.',
      UnauthenticatedFailure() => 'Please login to continue.',
      AuthFailure() => 'Authentication failed. Please login again.',
      NotFoundFailure() => 'Content not found.',
      ValidationFailure() => message,
      RateLimitFailure() => 'Too many requests. Please wait and try again.',
      SpotifyFailure() => message,
      _ => message,
    };
  }
}

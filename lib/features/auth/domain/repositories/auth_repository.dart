import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';

/// Repository interface for authentication operations.
abstract class AuthRepository {
  /// Logs in with Spotify OAuth.
  Future<Either<Failure, User>> login();

  /// Logs out the current user.
  Future<Either<Failure, void>> logout();

  /// Gets the currently authenticated user.
  Future<Either<Failure, User>> getCurrentUser();

  /// Checks if the user is authenticated.
  Future<bool> isAuthenticated();

  /// Refreshes the authentication token.
  Future<Either<Failure, void>> refreshToken();
}

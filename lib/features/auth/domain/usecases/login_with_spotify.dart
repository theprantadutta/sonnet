import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case for logging in with Spotify.
class LoginWithSpotify {
  LoginWithSpotify(this.repository);

  final AuthRepository repository;

  /// Executes the login flow.
  Future<Either<Failure, User>> call() async {
    return await repository.login();
  }
}

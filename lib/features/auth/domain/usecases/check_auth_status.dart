import '../repositories/auth_repository.dart';

/// Use case for checking authentication status.
class CheckAuthStatus {
  CheckAuthStatus(this.repository);

  final AuthRepository repository;

  /// Returns true if the user is authenticated.
  Future<bool> call() async {
    return await repository.isAuthenticated();
  }
}

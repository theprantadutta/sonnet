import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

/// Use case for logging out.
class Logout {
  Logout(this.repository);

  final AuthRepository repository;

  /// Executes the logout operation.
  Future<Either<Failure, void>> call() async {
    return await repository.logout();
  }
}

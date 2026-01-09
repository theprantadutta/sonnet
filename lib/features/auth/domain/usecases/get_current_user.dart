import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case for getting the current authenticated user.
class GetCurrentUser {
  GetCurrentUser(this.repository);

  final AuthRepository repository;

  /// Gets the current user.
  Future<Either<Failure, User>> call() async {
    return await repository.getCurrentUser();
  }
}

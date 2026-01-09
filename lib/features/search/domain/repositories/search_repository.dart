import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/track_model.dart';
import '../../data/datasources/search_remote_datasource.dart';

/// Repository interface for search operations.
abstract class SearchRepository {
  Future<Either<Failure, SearchResults>> search(String query, {int limit});
  Future<Either<Failure, List<Category>>> getCategories({int limit});
}

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/track_model.dart';

/// Repository interface for home feature.
abstract class HomeRepository {
  Future<Either<Failure, List<Track>>> getTopTracks({
    String timeRange = 'medium_term',
    int limit = 20,
  });

  Future<Either<Failure, List<Track>>> getRecentlyPlayed({int limit = 20});

  Future<Either<Failure, List<Playlist>>> getFeaturedPlaylists({int limit = 10});

  Future<Either<Failure, List<Playlist>>> getUserPlaylists({int limit = 10});
}

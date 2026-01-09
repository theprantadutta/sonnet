import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/track_model.dart';

/// Repository interface for library operations.
abstract class LibraryRepository {
  Future<Either<Failure, List<Playlist>>> getUserPlaylists({int limit, int offset});
  Future<Either<Failure, List<Track>>> getLikedSongs({int limit, int offset});
  Future<Either<Failure, List<Artist>>> getFollowedArtists({int limit});
  Future<Either<Failure, List<Album>>> getSavedAlbums({int limit, int offset});
}

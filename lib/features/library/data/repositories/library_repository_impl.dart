import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/library_repository.dart';
import '../datasources/library_remote_datasource.dart';

/// Implementation of [LibraryRepository].
class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl({
    required LibraryRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  final LibraryRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<Playlist>>> getUserPlaylists({
    int limit = 20,
    int offset = 0,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final playlists = await _remoteDataSource.getUserPlaylists(
        limit: limit,
        offset: offset,
      );
      return Right(playlists);
    } on TokenExpiredException {
      return const Left(TokenExpiredFailure());
    } on SpotifyApiException catch (e) {
      return Left(SpotifyFailure(message: e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Track>>> getLikedSongs({
    int limit = 20,
    int offset = 0,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final tracks = await _remoteDataSource.getLikedSongs(
        limit: limit,
        offset: offset,
      );
      return Right(tracks);
    } on TokenExpiredException {
      return const Left(TokenExpiredFailure());
    } on SpotifyApiException catch (e) {
      return Left(SpotifyFailure(message: e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Artist>>> getFollowedArtists({int limit = 20}) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final artists = await _remoteDataSource.getFollowedArtists(limit: limit);
      return Right(artists);
    } on TokenExpiredException {
      return const Left(TokenExpiredFailure());
    } on SpotifyApiException catch (e) {
      return Left(SpotifyFailure(message: e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Album>>> getSavedAlbums({
    int limit = 20,
    int offset = 0,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final albums = await _remoteDataSource.getSavedAlbums(
        limit: limit,
        offset: offset,
      );
      return Right(albums);
    } on TokenExpiredException {
      return const Left(TokenExpiredFailure());
    } on SpotifyApiException catch (e) {
      return Left(SpotifyFailure(message: e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}

import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/track_model.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_remote_datasource.dart';

/// Implementation of [HomeRepository].
class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({
    required HomeRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  final HomeRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<Track>>> getTopTracks({
    String timeRange = 'medium_term',
    int limit = 20,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final tracks = await _remoteDataSource.getTopTracks(
        timeRange: timeRange,
        limit: limit,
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
  Future<Either<Failure, List<Track>>> getRecentlyPlayed({int limit = 20}) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final tracks = await _remoteDataSource.getRecentlyPlayed(limit: limit);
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
  Future<Either<Failure, List<Playlist>>> getFeaturedPlaylists({
    int limit = 10,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final playlists = await _remoteDataSource.getFeaturedPlaylists(limit: limit);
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
  Future<Either<Failure, List<Playlist>>> getUserPlaylists({int limit = 10}) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final playlists = await _remoteDataSource.getUserPlaylists(limit: limit);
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
}

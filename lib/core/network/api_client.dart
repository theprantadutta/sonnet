import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';
import '../errors/exceptions.dart';

/// Base API client for making HTTP requests.
///
/// Handles common functionality like authentication headers,
/// error handling, and request/response logging.
class ApiClient {
  ApiClient({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage {
    _setupInterceptors();
  }

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  /// Sets up interceptors for authentication and error handling.
  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );
  }

  /// Adds authentication header to requests.
  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add auth token if available and not an auth endpoint
    if (!options.path.contains('accounts.spotify.com')) {
      final token = await _secureStorage.read(key: ApiConstants.accessTokenKey);
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  /// Handles successful responses.
  void _onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    handler.next(response);
  }

  /// Handles errors and transforms them to app exceptions.
  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = error.response?.statusCode;

    if (statusCode == 401) {
      // Token expired, try to refresh
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        // Retry the original request
        try {
          final response = await _retryRequest(error.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          return handler.reject(error);
        }
      }
      return handler.reject(
        DioException(
          requestOptions: error.requestOptions,
          error: const TokenExpiredException(),
          type: DioExceptionType.badResponse,
        ),
      );
    }

    handler.next(error);
  }

  /// Attempts to refresh the access token.
  Future<bool> _tryRefreshToken() async {
    final refreshToken = await _secureStorage.read(
      key: ApiConstants.refreshTokenKey,
    );
    if (refreshToken == null) return false;

    try {
      final response = await _dio.post(
        ApiConstants.spotifyTokenEndpoint,
        data: {
          'grant_type': 'refresh_token',
          'refresh_token': refreshToken,
          'client_id': ApiConstants.spotifyClientId,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        await _secureStorage.write(
          key: ApiConstants.accessTokenKey,
          value: data['access_token'] as String,
        );
        if (data['refresh_token'] != null) {
          await _secureStorage.write(
            key: ApiConstants.refreshTokenKey,
            value: data['refresh_token'] as String,
          );
        }
        return true;
      }
    } catch (_) {
      // Refresh failed
    }
    return false;
  }

  /// Retries a failed request with new auth token.
  Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final token = await _secureStorage.read(key: ApiConstants.accessTokenKey);
    requestOptions.headers['Authorization'] = 'Bearer $token';
    return _dio.fetch(requestOptions);
  }

  /// Makes a GET request.
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Makes a POST request.
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Makes a PUT request.
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Makes a DELETE request.
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Transforms DioException to app-specific exceptions.
  AppException _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException('Connection timeout');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 500;
        if (statusCode == 401) {
          return const TokenExpiredException();
        }
        if (statusCode == 429) {
          return const RateLimitException();
        }
        return SpotifyApiException.fromResponse(
          statusCode,
          e.response?.data?['error']?['message'] as String?,
        );
      case DioExceptionType.cancel:
        return const NetworkException('Request cancelled');
      case DioExceptionType.unknown:
        if (e.error is AppException) {
          return e.error as AppException;
        }
        return const NetworkException('Unknown network error');
      default:
        return const NetworkException('Network error');
    }
  }
}

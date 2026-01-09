import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/pkce_helper.dart';
import '../models/user_model.dart';
import '../models/auth_tokens_model.dart';

/// Remote data source for Spotify authentication.
///
/// Handles OAuth 2.0 PKCE flow for Spotify login.
abstract class SpotifyAuthRemoteDataSource {
  /// Initiates the OAuth login flow and returns auth tokens.
  Future<AuthTokensModel> login();

  /// Refreshes the access token using the refresh token.
  Future<AuthTokensModel> refreshToken();

  /// Gets the current user's profile from Spotify.
  Future<UserModel> getCurrentUser();

  /// Logs out the user by clearing stored tokens.
  Future<void> logout();

  /// Checks if user has valid stored tokens.
  Future<bool> hasValidTokens();
}

/// Implementation of [SpotifyAuthRemoteDataSource].
class SpotifyAuthRemoteDataSourceImpl implements SpotifyAuthRemoteDataSource {
  SpotifyAuthRemoteDataSourceImpl({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  @override
  Future<AuthTokensModel> login() async {
    // Generate PKCE parameters
    final codeVerifier = PkceHelper.generateCodeVerifier();
    final codeChallenge = PkceHelper.generateCodeChallenge(codeVerifier);
    final state = PkceHelper.generateState();

    // Build authorization URL
    final authUrl = Uri.parse(ApiConstants.spotifyAuthEndpoint).replace(
      queryParameters: {
        'client_id': ApiConstants.spotifyClientId,
        'response_type': 'code',
        'redirect_uri': ApiConstants.spotifyRedirectUri,
        'scope': ApiConstants.spotifyScopes.join(' '),
        'code_challenge_method': 'S256',
        'code_challenge': codeChallenge,
        'state': state,
      },
    );

    try {
      // Launch OAuth flow
      final result = await FlutterWebAuth2.authenticate(
        url: authUrl.toString(),
        callbackUrlScheme: 'sonnet',
      );

      // Parse the callback URL
      final uri = Uri.parse(result);
      final returnedState = uri.queryParameters['state'];
      final code = uri.queryParameters['code'];
      final error = uri.queryParameters['error'];

      // Check for errors
      if (error != null) {
        throw AuthException('Authorization denied: $error');
      }

      // Validate state to prevent CSRF
      if (returnedState != state) {
        throw const AuthException('Invalid state parameter');
      }

      if (code == null) {
        throw const AuthException('No authorization code received');
      }

      // Exchange code for tokens
      return await _exchangeCodeForTokens(code, codeVerifier);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Login failed: ${e.toString()}');
    }
  }

  /// Exchanges authorization code for access and refresh tokens.
  Future<AuthTokensModel> _exchangeCodeForTokens(
    String code,
    String codeVerifier,
  ) async {
    try {
      final response = await _dio.post(
        ApiConstants.spotifyTokenEndpoint,
        data: {
          'grant_type': 'authorization_code',
          'code': code,
          'redirect_uri': ApiConstants.spotifyRedirectUri,
          'client_id': ApiConstants.spotifyClientId,
          'code_verifier': codeVerifier,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      if (response.statusCode == 200) {
        final tokens = AuthTokensModel.fromJson(response.data);
        await _saveTokens(tokens);
        return tokens;
      } else {
        throw const AuthException('Failed to exchange authorization code');
      }
    } on DioException catch (e) {
      throw AuthException(
        'Token exchange failed: ${e.response?.data?['error_description'] ?? e.message}',
      );
    }
  }

  @override
  Future<AuthTokensModel> refreshToken() async {
    final storedRefreshToken = await _secureStorage.read(
      key: ApiConstants.refreshTokenKey,
    );

    if (storedRefreshToken == null) {
      throw const TokenExpiredException('No refresh token available');
    }

    try {
      final response = await _dio.post(
        ApiConstants.spotifyTokenEndpoint,
        data: {
          'grant_type': 'refresh_token',
          'refresh_token': storedRefreshToken,
          'client_id': ApiConstants.spotifyClientId,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      if (response.statusCode == 200) {
        final tokens = AuthTokensModel.fromJson(response.data);
        await _saveTokens(tokens);
        return tokens;
      } else {
        throw const TokenRefreshException();
      }
    } on DioException catch (e) {
      throw TokenRefreshException(
        'Token refresh failed: ${e.response?.data?['error_description'] ?? e.message}',
      );
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final accessToken = await _secureStorage.read(
      key: ApiConstants.accessTokenKey,
    );

    if (accessToken == null) {
      throw const UnauthenticatedException();
    }

    try {
      final response = await _dio.get(
        '${ApiConstants.spotifyApiBaseUrl}${ApiConstants.meEndpoint}',
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      } else {
        throw const AuthException('Failed to get user profile');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const TokenExpiredException();
      }
      throw AuthException('Failed to get user: ${e.message}');
    }
  }

  @override
  Future<void> logout() async {
    await _secureStorage.delete(key: ApiConstants.accessTokenKey);
    await _secureStorage.delete(key: ApiConstants.refreshTokenKey);
    await _secureStorage.delete(key: ApiConstants.tokenExpiryKey);
    await _secureStorage.delete(key: ApiConstants.userProfileKey);
  }

  @override
  Future<bool> hasValidTokens() async {
    final accessToken = await _secureStorage.read(
      key: ApiConstants.accessTokenKey,
    );
    final expiryString = await _secureStorage.read(
      key: ApiConstants.tokenExpiryKey,
    );

    if (accessToken == null || expiryString == null) {
      return false;
    }

    final expiry = DateTime.tryParse(expiryString);
    if (expiry == null) return false;

    // Consider token valid if it expires in more than 5 minutes
    return expiry.isAfter(DateTime.now().add(const Duration(minutes: 5)));
  }

  /// Saves tokens to secure storage.
  Future<void> _saveTokens(AuthTokensModel tokens) async {
    await _secureStorage.write(
      key: ApiConstants.accessTokenKey,
      value: tokens.accessToken,
    );

    if (tokens.refreshToken != null) {
      await _secureStorage.write(
        key: ApiConstants.refreshTokenKey,
        value: tokens.refreshToken,
      );
    }

    final expiry = DateTime.now().add(Duration(seconds: tokens.expiresIn));
    await _secureStorage.write(
      key: ApiConstants.tokenExpiryKey,
      value: expiry.toIso8601String(),
    );
  }
}

import '../../domain/entities/auth_tokens.dart';

/// Model for Spotify OAuth tokens.
class AuthTokensModel extends AuthTokens {
  const AuthTokensModel({
    required super.accessToken,
    super.refreshToken,
    required super.expiresIn,
    required super.tokenType,
    super.scope,
  });

  /// Creates an [AuthTokensModel] from JSON response.
  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String?,
      expiresIn: json['expires_in'] as int,
      tokenType: json['token_type'] as String,
      scope: json['scope'] as String?,
    );
  }

  /// Converts to JSON.
  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_in': expiresIn,
      'token_type': tokenType,
      'scope': scope,
    };
  }
}

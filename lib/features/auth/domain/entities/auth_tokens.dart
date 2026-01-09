import 'package:equatable/equatable.dart';

/// Entity representing OAuth tokens.
class AuthTokens extends Equatable {
  const AuthTokens({
    required this.accessToken,
    this.refreshToken,
    required this.expiresIn,
    required this.tokenType,
    this.scope,
  });

  /// The access token for API requests.
  final String accessToken;

  /// The refresh token for obtaining new access tokens.
  final String? refreshToken;

  /// Token expiry time in seconds.
  final int expiresIn;

  /// The token type (usually "Bearer").
  final String tokenType;

  /// Space-separated list of granted scopes.
  final String? scope;

  @override
  List<Object?> get props => [
        accessToken,
        refreshToken,
        expiresIn,
        tokenType,
        scope,
      ];
}

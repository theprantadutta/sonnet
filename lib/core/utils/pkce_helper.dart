import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Helper class for PKCE (Proof Key for Code Exchange) authentication.
///
/// PKCE is an OAuth 2.0 security extension that prevents authorization
/// code interception attacks.
class PkceHelper {
  /// Generates a cryptographically random code verifier.
  ///
  /// The verifier is a high-entropy random string between 43-128 characters.
  static String generateCodeVerifier() {
    final random = Random.secure();
    final bytes = List<int>.generate(64, (_) => random.nextInt(256));
    return base64UrlEncode(bytes)
        .replaceAll('=', '')
        .replaceAll('+', '-')
        .replaceAll('/', '_');
  }

  /// Generates a code challenge from the code verifier.
  ///
  /// The challenge is a base64url-encoded SHA256 hash of the verifier.
  static String generateCodeChallenge(String codeVerifier) {
    final bytes = utf8.encode(codeVerifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes)
        .replaceAll('=', '')
        .replaceAll('+', '-')
        .replaceAll('/', '_');
  }

  /// Generates a random state parameter for CSRF protection.
  static String generateState() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}

import 'package:equatable/equatable.dart';

/// Entity representing a Spotify user.
class User extends Equatable {
  const User({
    required this.id,
    required this.displayName,
    this.email,
    this.imageUrl,
    required this.country,
    required this.product,
    required this.followers,
    this.externalUrl,
  });

  /// The Spotify user ID.
  final String id;

  /// The user's display name.
  final String displayName;

  /// The user's email address.
  final String? email;

  /// URL to the user's profile image.
  final String? imageUrl;

  /// The user's country code (ISO 3166-1 alpha-2).
  final String country;

  /// The user's Spotify subscription level (free, premium, etc).
  final String product;

  /// The total number of followers.
  final int followers;

  /// External URL to the user's Spotify profile.
  final String? externalUrl;

  /// Whether the user has a premium subscription.
  bool get isPremium => product == 'premium';

  @override
  List<Object?> get props => [
        id,
        displayName,
        email,
        imageUrl,
        country,
        product,
        followers,
        externalUrl,
      ];
}

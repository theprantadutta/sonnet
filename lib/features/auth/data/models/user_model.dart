import '../../domain/entities/user.dart';

/// Model for Spotify user profile.
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.displayName,
    super.email,
    super.imageUrl,
    required super.country,
    required super.product,
    required super.followers,
    super.externalUrl,
  });

  /// Creates a [UserModel] from JSON response.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Get the best quality image
    String? imageUrl;
    final images = json['images'] as List?;
    if (images != null && images.isNotEmpty) {
      // Sort by size (larger first) and get the first one
      final sortedImages = List<Map<String, dynamic>>.from(images);
      sortedImages.sort((a, b) {
        final aSize = (a['height'] as int?) ?? 0;
        final bSize = (b['height'] as int?) ?? 0;
        return bSize.compareTo(aSize);
      });
      imageUrl = sortedImages.first['url'] as String?;
    }

    return UserModel(
      id: json['id'] as String,
      displayName: json['display_name'] as String? ?? 'Spotify User',
      email: json['email'] as String?,
      imageUrl: imageUrl,
      country: json['country'] as String? ?? 'US',
      product: json['product'] as String? ?? 'free',
      followers: (json['followers']?['total'] as int?) ?? 0,
      externalUrl: json['external_urls']?['spotify'] as String?,
    );
  }

  /// Converts to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'email': email,
      'images': imageUrl != null ? [{'url': imageUrl}] : [],
      'country': country,
      'product': product,
      'followers': {'total': followers},
      'external_urls': {'spotify': externalUrl},
    };
  }

  /// Creates a copy with updated fields.
  UserModel copyWith({
    String? id,
    String? displayName,
    String? email,
    String? imageUrl,
    String? country,
    String? product,
    int? followers,
    String? externalUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      imageUrl: imageUrl ?? this.imageUrl,
      country: country ?? this.country,
      product: product ?? this.product,
      followers: followers ?? this.followers,
      externalUrl: externalUrl ?? this.externalUrl,
    );
  }
}

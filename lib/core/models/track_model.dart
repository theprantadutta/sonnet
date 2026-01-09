import 'package:equatable/equatable.dart';

/// Model representing a Spotify track.
class Track extends Equatable {
  const Track({
    required this.id,
    required this.name,
    required this.artists,
    required this.album,
    required this.durationMs,
    this.previewUrl,
    this.explicit = false,
    this.popularity = 0,
    this.trackNumber = 1,
    this.uri,
  });

  final String id;
  final String name;
  final List<Artist> artists;
  final Album album;
  final int durationMs;
  final String? previewUrl;
  final bool explicit;
  final int popularity;
  final int trackNumber;
  final String? uri;

  /// Formatted duration string (e.g., "3:45")
  String get durationFormatted {
    final minutes = (durationMs / 60000).floor();
    final seconds = ((durationMs % 60000) / 1000).floor();
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Primary artist name
  String get artistName => artists.isNotEmpty ? artists.first.name : 'Unknown Artist';

  /// All artists as comma-separated string
  String get artistNames => artists.map((a) => a.name).join(', ');

  /// Album art URL
  String? get imageUrl => album.imageUrl;

  factory Track.fromJson(Map<String, dynamic> json) {
    final artistsList = (json['artists'] as List?)
            ?.map((a) => Artist.fromJson(a as Map<String, dynamic>))
            .toList() ??
        [];

    final albumData = json['album'] as Map<String, dynamic>?;
    final album = albumData != null
        ? Album.fromJson(albumData)
        : const Album(id: '', name: 'Unknown Album', images: []);

    return Track(
      id: json['id'] as String,
      name: json['name'] as String,
      artists: artistsList,
      album: album,
      durationMs: json['duration_ms'] as int? ?? 0,
      previewUrl: json['preview_url'] as String?,
      explicit: json['explicit'] as bool? ?? false,
      popularity: json['popularity'] as int? ?? 0,
      trackNumber: json['track_number'] as int? ?? 1,
      uri: json['uri'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'artists': artists.map((a) => a.toJson()).toList(),
      'album': album.toJson(),
      'duration_ms': durationMs,
      'preview_url': previewUrl,
      'explicit': explicit,
      'popularity': popularity,
      'track_number': trackNumber,
      'uri': uri,
    };
  }

  @override
  List<Object?> get props => [id, name, artists, album, durationMs, uri];
}

/// Model representing a Spotify artist.
class Artist extends Equatable {
  const Artist({
    required this.id,
    required this.name,
    this.imageUrl,
    this.genres = const [],
    this.followers = 0,
    this.popularity = 0,
    this.uri,
  });

  final String id;
  final String name;
  final String? imageUrl;
  final List<String> genres;
  final int followers;
  final int popularity;
  final String? uri;

  factory Artist.fromJson(Map<String, dynamic> json) {
    String? imageUrl;
    final images = json['images'] as List?;
    if (images != null && images.isNotEmpty) {
      imageUrl = images.first['url'] as String?;
    }

    return Artist(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: imageUrl,
      genres: (json['genres'] as List?)?.cast<String>() ?? [],
      followers: (json['followers']?['total'] as int?) ?? 0,
      popularity: json['popularity'] as int? ?? 0,
      uri: json['uri'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'images': imageUrl != null ? [{'url': imageUrl}] : [],
      'genres': genres,
      'followers': {'total': followers},
      'popularity': popularity,
      'uri': uri,
    };
  }

  @override
  List<Object?> get props => [id, name, imageUrl, genres, followers];
}

/// Model representing a Spotify album.
class Album extends Equatable {
  const Album({
    required this.id,
    required this.name,
    required this.images,
    this.artists = const [],
    this.releaseDate,
    this.totalTracks = 0,
    this.albumType = 'album',
    this.uri,
  });

  final String id;
  final String name;
  final List<SpotifyImage> images;
  final List<Artist> artists;
  final String? releaseDate;
  final int totalTracks;
  final String albumType;
  final String? uri;

  /// Get the best quality image URL
  String? get imageUrl => images.isNotEmpty ? images.first.url : null;

  /// Get release year
  String? get releaseYear {
    if (releaseDate == null) return null;
    return releaseDate!.split('-').first;
  }

  factory Album.fromJson(Map<String, dynamic> json) {
    final imagesList = (json['images'] as List?)
            ?.map((i) => SpotifyImage.fromJson(i as Map<String, dynamic>))
            .toList() ??
        [];

    final artistsList = (json['artists'] as List?)
            ?.map((a) => Artist.fromJson(a as Map<String, dynamic>))
            .toList() ??
        [];

    return Album(
      id: json['id'] as String,
      name: json['name'] as String,
      images: imagesList,
      artists: artistsList,
      releaseDate: json['release_date'] as String?,
      totalTracks: json['total_tracks'] as int? ?? 0,
      albumType: json['album_type'] as String? ?? 'album',
      uri: json['uri'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'images': images.map((i) => i.toJson()).toList(),
      'artists': artists.map((a) => a.toJson()).toList(),
      'release_date': releaseDate,
      'total_tracks': totalTracks,
      'album_type': albumType,
      'uri': uri,
    };
  }

  @override
  List<Object?> get props => [id, name, images, artists, releaseDate];
}

/// Model representing a Spotify playlist.
class Playlist extends Equatable {
  const Playlist({
    required this.id,
    required this.name,
    this.description,
    required this.images,
    required this.owner,
    this.isPublic = true,
    this.isCollaborative = false,
    this.totalTracks = 0,
    this.uri,
  });

  final String id;
  final String name;
  final String? description;
  final List<SpotifyImage> images;
  final PlaylistOwner owner;
  final bool isPublic;
  final bool isCollaborative;
  final int totalTracks;
  final String? uri;

  /// Get the best quality image URL
  String? get imageUrl => images.isNotEmpty ? images.first.url : null;

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final imagesList = (json['images'] as List?)
            ?.map((i) => SpotifyImage.fromJson(i as Map<String, dynamic>))
            .toList() ??
        [];

    final ownerData = json['owner'] as Map<String, dynamic>?;
    final owner = ownerData != null
        ? PlaylistOwner.fromJson(ownerData)
        : const PlaylistOwner(id: '', displayName: 'Unknown');

    return Playlist(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      images: imagesList,
      owner: owner,
      isPublic: json['public'] as bool? ?? true,
      isCollaborative: json['collaborative'] as bool? ?? false,
      totalTracks: (json['tracks']?['total'] as int?) ?? 0,
      uri: json['uri'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'images': images.map((i) => i.toJson()).toList(),
      'owner': owner.toJson(),
      'public': isPublic,
      'collaborative': isCollaborative,
      'tracks': {'total': totalTracks},
      'uri': uri,
    };
  }

  @override
  List<Object?> get props => [id, name, description, images, owner, totalTracks];
}

/// Model representing a playlist owner.
class PlaylistOwner extends Equatable {
  const PlaylistOwner({
    required this.id,
    required this.displayName,
    this.uri,
  });

  final String id;
  final String displayName;
  final String? uri;

  factory PlaylistOwner.fromJson(Map<String, dynamic> json) {
    return PlaylistOwner(
      id: json['id'] as String,
      displayName: json['display_name'] as String? ?? 'Unknown',
      uri: json['uri'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'uri': uri,
    };
  }

  @override
  List<Object?> get props => [id, displayName];
}

/// Model representing a Spotify image.
class SpotifyImage extends Equatable {
  const SpotifyImage({
    required this.url,
    this.width,
    this.height,
  });

  final String url;
  final int? width;
  final int? height;

  factory SpotifyImage.fromJson(Map<String, dynamic> json) {
    return SpotifyImage(
      url: json['url'] as String,
      width: json['width'] as int?,
      height: json['height'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'width': width,
      'height': height,
    };
  }

  @override
  List<Object?> get props => [url, width, height];
}

/// Model representing a category.
class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.icons,
  });

  final String id;
  final String name;
  final List<SpotifyImage> icons;

  String? get iconUrl => icons.isNotEmpty ? icons.first.url : null;

  factory Category.fromJson(Map<String, dynamic> json) {
    final iconsList = (json['icons'] as List?)
            ?.map((i) => SpotifyImage.fromJson(i as Map<String, dynamic>))
            .toList() ??
        [];

    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      icons: iconsList,
    );
  }

  @override
  List<Object?> get props => [id, name, icons];
}

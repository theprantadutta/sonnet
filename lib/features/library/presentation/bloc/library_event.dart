import 'package:equatable/equatable.dart';

/// Events for the library BLoC.
abstract class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => [];
}

/// Load library data.
class LibraryLoadRequested extends LibraryEvent {
  const LibraryLoadRequested();
}

/// Refresh library data.
class LibraryRefreshRequested extends LibraryEvent {
  const LibraryRefreshRequested();
}

/// Change filter.
class LibraryFilterChanged extends LibraryEvent {
  const LibraryFilterChanged(this.filter);

  final LibraryFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Filter options for library.
enum LibraryFilter { playlists, artists, albums, podcasts }

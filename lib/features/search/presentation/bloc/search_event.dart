import 'package:equatable/equatable.dart';

/// Events for the search BLoC.
abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

/// Query text changed.
class SearchQueryChanged extends SearchEvent {
  const SearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Submit search (e.g., from keyboard).
class SearchSubmitted extends SearchEvent {
  const SearchSubmitted(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Clear search results.
class SearchCleared extends SearchEvent {
  const SearchCleared();
}

/// Load browse categories.
class SearchCategoriesRequested extends SearchEvent {
  const SearchCategoriesRequested();
}

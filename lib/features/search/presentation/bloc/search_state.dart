import 'package:equatable/equatable.dart';
import '../../../../core/models/track_model.dart';
import '../../data/datasources/search_remote_datasource.dart';

/// Status of search operations.
enum SearchStatus { initial, loading, loaded, error }

/// State for the search BLoC.
class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.results = const SearchResults(),
    this.categories = const [],
    this.errorMessage,
    this.categoriesLoading = false,
  });

  final SearchStatus status;
  final String query;
  final SearchResults results;
  final List<Category> categories;
  final String? errorMessage;
  final bool categoriesLoading;

  /// Whether we have any search results.
  bool get hasResults => !results.isEmpty;

  /// Whether we are currently searching.
  bool get isSearching => status == SearchStatus.loading;

  /// Whether we should show the browse view.
  bool get showBrowse => query.isEmpty && status != SearchStatus.loading;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    SearchResults? results,
    List<Category>? categories,
    String? errorMessage,
    bool? categoriesLoading,
    bool clearError = false,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      results: results ?? this.results,
      categories: categories ?? this.categories,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      categoriesLoading: categoriesLoading ?? this.categoriesLoading,
    );
  }

  @override
  List<Object?> get props => [
        status,
        query,
        results,
        categories,
        errorMessage,
        categoriesLoading,
      ];
}

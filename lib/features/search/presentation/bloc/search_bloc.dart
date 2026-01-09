import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/search_remote_datasource.dart';
import '../../domain/repositories/search_repository.dart';
import 'search_event.dart';
import 'search_state.dart';

/// BLoC for managing search functionality.
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({required SearchRepository searchRepository})
      : _searchRepository = searchRepository,
        super(const SearchState()) {
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: _debounce(const Duration(milliseconds: 400)),
    );
    on<SearchSubmitted>(_onSubmitted);
    on<SearchCleared>(_onCleared);
    on<SearchCategoriesRequested>(_onCategoriesRequested);
  }

  final SearchRepository _searchRepository;

  /// Creates a debounce transformer.
  EventTransformer<T> _debounce<T>(Duration duration) {
    return (events, mapper) => events
        .debounce(duration)
        .asyncExpand(mapper);
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(state.copyWith(
        status: SearchStatus.initial,
        query: '',
        results: const SearchResults(),
        clearError: true,
      ));
      return;
    }

    emit(state.copyWith(
      status: SearchStatus.loading,
      query: query,
      clearError: true,
    ));

    final result = await _searchRepository.search(query);

    result.fold(
      (failure) => emit(state.copyWith(
        status: SearchStatus.error,
        errorMessage: failure.message,
      )),
      (results) => emit(state.copyWith(
        status: SearchStatus.loaded,
        results: results,
      )),
    );
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      return;
    }

    emit(state.copyWith(
      status: SearchStatus.loading,
      query: query,
      clearError: true,
    ));

    final result = await _searchRepository.search(query, limit: 20);

    result.fold(
      (failure) => emit(state.copyWith(
        status: SearchStatus.error,
        errorMessage: failure.message,
      )),
      (results) => emit(state.copyWith(
        status: SearchStatus.loaded,
        results: results,
      )),
    );
  }

  void _onCleared(
    SearchCleared event,
    Emitter<SearchState> emit,
  ) {
    emit(state.copyWith(
      status: SearchStatus.initial,
      query: '',
      results: const SearchResults(),
      clearError: true,
    ));
  }

  Future<void> _onCategoriesRequested(
    SearchCategoriesRequested event,
    Emitter<SearchState> emit,
  ) async {
    if (state.categories.isNotEmpty) return;

    emit(state.copyWith(categoriesLoading: true));

    final result = await _searchRepository.getCategories();

    result.fold(
      (failure) => emit(state.copyWith(
        categoriesLoading: false,
        errorMessage: failure.message,
      )),
      (categories) => emit(state.copyWith(
        categoriesLoading: false,
        categories: categories,
      )),
    );
  }
}

/// Extension for debounce on Stream.
extension _StreamDebounce<T> on Stream<T> {
  Stream<T> debounce(Duration duration) {
    Timer? timer;
    late T lastEvent;

    return transform(
      StreamTransformer<T, T>.fromHandlers(
        handleData: (data, sink) {
          lastEvent = data;
          timer?.cancel();
          timer = Timer(duration, () => sink.add(lastEvent));
        },
        handleDone: (sink) {
          timer?.cancel();
          sink.close();
        },
      ),
    );
  }
}

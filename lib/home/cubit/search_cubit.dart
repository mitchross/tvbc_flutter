import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../models/search_result.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository) : super(const SearchState());

  final TvbcRepository _repository;
  String _lastTerm = '';
  int _requestId = 0;

  Future<void> search(String term, {SearchType? type}) async {
    final searchType = type ?? state.searchType;
    if (term.trim().isEmpty) {
      _requestId++;
      _lastTerm = '';
      emit(state.copyWith(
        status: SearchStatus.initial,
        searchType: searchType,
        currentPage: 1,
        totalPages: 1,
        totalResults: 0,
        isLoadingMore: false,
        pageError: false,
      ));
      return;
    }
    final requestId = ++_requestId;
    _lastTerm = term;
    emit(state.copyWith(
      status: SearchStatus.loading,
      searchType: searchType,
      currentPage: 1,
      isLoadingMore: false,
      pageError: false,
    ));
    try {
      if (searchType == SearchType.tv) {
        final r = await _repository.searchTVShows(term, page: 1);
        if (requestId != _requestId) return;
        emit(state.copyWith(
          status: SearchStatus.success,
          searchResults: (r.results ?? [])
              .map((e) => SearchResult(
                    imageLink: e.posterPath,
                    backdropPath: e.backdropPath,
                    firstAirDate: e.firstAirDate,
                    title: e.title,
                    score: e.voteAverage,
                    id: e.id?.toString(),
                    searchType: SearchType.tv,
                  ))
              .toList(),
          currentPage: r.page,
          totalPages: r.totalPages,
          totalResults: r.totalResults,
        ));
      } else {
        final r = await _repository.searchMovies(term, page: 1);
        if (requestId != _requestId) return;
        emit(state.copyWith(
          status: SearchStatus.success,
          searchResults: (r.results ?? [])
              .map((e) => SearchResult(
                    imageLink: e.posterPath,
                    backdropPath: e.backdropPath,
                    firstAirDate: e.firstAirDate,
                    title: e.title,
                    score: e.voteAverage,
                    id: e.id?.toString(),
                    searchType: SearchType.movie,
                  ))
              .toList(),
          currentPage: r.page,
          totalPages: r.totalPages,
          totalResults: r.totalResults,
        ));
      }
    } on Exception {
      if (requestId == _requestId) {
        emit(state.copyWith(status: SearchStatus.failure));
      }
    }
  }

  Future<void> loadMore() async {
    if (_lastTerm.isEmpty || state.currentPage >= state.totalPages) return;
    final nextPage = state.currentPage + 1;
    final requestId = ++_requestId;
    emit(state.copyWith(isLoadingMore: true, pageError: false));
    try {
      final type = state.searchType;
      if (type == SearchType.tv) {
        final r = await _repository.searchTVShows(_lastTerm, page: nextPage);
        if (requestId != _requestId) return;
        final existing = state.searchResults ?? [];
        final seen = existing.map((e) => '${e.searchType}:${e.id}').toSet();
        final appended = (r.results ?? []).where((e) {
          final key = '${SearchType.tv}:${e.id}';
          if (seen.contains(key)) return false;
          seen.add(key);
          return true;
        }).map((e) => SearchResult(
              imageLink: e.posterPath,
              backdropPath: e.backdropPath,
              firstAirDate: e.firstAirDate,
              title: e.title,
              score: e.voteAverage,
              id: e.id?.toString(),
              searchType: SearchType.tv,
            ));
        emit(state.copyWith(
          currentPage: r.page,
          totalPages: r.totalPages,
          totalResults: r.totalResults,
          isLoadingMore: false,
          searchResults: [...existing, ...appended],
        ));
      } else {
        final r = await _repository.searchMovies(_lastTerm, page: nextPage);
        if (requestId != _requestId) return;
        final existing = state.searchResults ?? [];
        final seen = existing.map((e) => '${e.searchType}:${e.id}').toSet();
        final appended = (r.results ?? []).where((e) {
          final key = '${SearchType.movie}:${e.id}';
          if (seen.contains(key)) return false;
          seen.add(key);
          return true;
        }).map((e) => SearchResult(
              imageLink: e.posterPath,
              backdropPath: e.backdropPath,
              firstAirDate: e.firstAirDate,
              title: e.title,
              score: e.voteAverage,
              id: e.id?.toString(),
              searchType: SearchType.movie,
            ));
        emit(state.copyWith(
          currentPage: r.page,
          totalPages: r.totalPages,
          totalResults: r.totalResults,
          isLoadingMore: false,
          searchResults: [...existing, ...appended],
        ));
      }
    } on Exception {
      if (requestId == _requestId) {
        emit(state.copyWith(isLoadingMore: false, pageError: true));
      }
    }
  }

  void setType(SearchType type) {
    if (_lastTerm.isEmpty) {
      emit(state.copyWith(status: SearchStatus.initial, searchType: type));
      return;
    }
    search(_lastTerm, type: type);
  }

  void retry() {
    if (_lastTerm.isNotEmpty) search(_lastTerm);
  }
}

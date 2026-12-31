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
      emit(
          state.copyWith(status: SearchStatus.initial, searchType: searchType));
      return;
    }
    final requestId = ++_requestId;
    _lastTerm = term;
    emit(state.copyWith(status: SearchStatus.loading, searchType: searchType));
    try {
      if (searchType == SearchType.tv) {
        final r = await _repository.searchTVShows(term);
        if (requestId != _requestId) return;
        emit(state.copyWith(
          status: SearchStatus.success,
          searchResults: (r.results ?? [])
              .map((e) => SearchResult(
                    imageLink: e.posterPath,
                    title: e.title,
                    score: e.voteAverage,
                    id: e.id?.toString(),
                    searchType: SearchType.tv,
                  ))
              .toList(),
        ));
      } else {
        final r = await _repository.searchMovies(term);
        if (requestId != _requestId) return;
        emit(state.copyWith(
          status: SearchStatus.success,
          searchResults: (r.results ?? [])
              .map((e) => SearchResult(
                    imageLink: e.posterPath,
                    title: e.title,
                    score: e.voteAverage,
                    id: e.id?.toString(),
                    searchType: SearchType.movie,
                  ))
              .toList(),
        ));
      }
    } on Exception {
      if (requestId == _requestId) {
        emit(state.copyWith(status: SearchStatus.failure));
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

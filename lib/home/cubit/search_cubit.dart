import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../models/search_result.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository) : super(const SearchState());

  final TvbcRepository _repository;
  String _lastTerm = '';

  Future<void> search(String term, {SearchType? type}) async {
    final searchType = type ?? state.searchType;
    _lastTerm = term;
    emit(state.copyWith(status: SearchStatus.loading, searchType: searchType));
    try {
      if (searchType == SearchType.tv) {
        final r = await _repository.searchTVShows(term);
        emit(state.copyWith(
          status: SearchStatus.success,
          searchResults: (r.results ?? []).map((e) => SearchResult(
                imageLink: e.posterPath,
                title: e.title,
                score: e.voteAverage,
                id: e.id?.toString(),
                searchType: SearchType.tv,
              )).toList(),
        ));
      } else {
        final r = await _repository.searchMovies(term);
        emit(state.copyWith(
          status: SearchStatus.success,
          searchResults: (r.results ?? []).map((e) => SearchResult(
                imageLink: e.posterPath,
                title: e.title,
                score: e.voteAverage,
                id: e.id?.toString(),
                searchType: SearchType.movie,
              )).toList(),
        ));
      }
    } on Exception {
      emit(state.copyWith(status: SearchStatus.failure));
    }
  }

  void setType(SearchType type) {
    emit(state.copyWith(searchType: type));
    if (_lastTerm.isNotEmpty) search(_lastTerm, type: type);
  }
}

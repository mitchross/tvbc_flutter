import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_flutter/home/cubit/search_cubit.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

class FakeRepo extends TvbcRepository {
  Future<TvSearchResults> searchTVShows(String term, {int page = 1}) async =>
      const TvSearchResults(results: []);
  Future<MovieSearchResults> searchMovies(String term, {int page = 1}) async =>
      const MovieSearchResults(results: []);
}

void main() {
  test('initial state is idle, not loading', () {
    final cubit = SearchCubit(FakeRepo());
    expect(cubit.state.status, SearchStatus.initial);
    cubit.close();
  });
  test('empty search returns to initial', () async {
    final cubit = SearchCubit(FakeRepo());
    await cubit.search('   ');
    expect(cubit.state.status, SearchStatus.initial);
    cubit.close();
  });
  test('search returns success with zero results', () async {
    final cubit = SearchCubit(FakeRepo());
    await cubit.search('breaking bad');
    expect(cubit.state.status, SearchStatus.success);
    expect(cubit.state.searchResults, isEmpty);
    cubit.close();
  });
}

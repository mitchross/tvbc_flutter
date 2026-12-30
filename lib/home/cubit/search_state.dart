part of 'search_cubit.dart';

enum SearchStatus { initial, loading, success, failure }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.searchType = SearchType.tv,
    this.searchResults,
    this.searchTerm,
  });

  final SearchStatus status;
  final SearchType searchType;
  final List<SearchResult>? searchResults;
  final String? searchTerm;

  @override
  List<Object?> get props => [status, searchType, searchResults, searchTerm];

  SearchState copyWith({
    SearchStatus? status,
    SearchType? searchType,
    List<SearchResult>? searchResults,
    String? searchTerm,
  }) {
    return SearchState(
      status: status ?? this.status,
      searchType: searchType ?? this.searchType,
      searchResults: searchResults ?? this.searchResults,
      searchTerm: searchTerm ?? this.searchTerm,
    );
  }
}

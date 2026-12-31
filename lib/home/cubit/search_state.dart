part of 'search_cubit.dart';

enum SearchStatus { initial, loading, success, failure }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.searchType = SearchType.tv,
    this.searchResults,
    this.searchTerm,
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalResults = 0,
    this.isLoadingMore = false,
    this.pageError = false,
  });

  final SearchStatus status;
  final SearchType searchType;
  final List<SearchResult>? searchResults;
  final String? searchTerm;
  final int currentPage;
  final int totalPages;
  final int totalResults;
  final bool isLoadingMore;
  final bool pageError;

  @override
  List<Object?> get props => [
        status,
        searchType,
        searchResults,
        searchTerm,
        currentPage,
        totalPages,
        totalResults,
        isLoadingMore,
        pageError,
      ];

  SearchState copyWith({
    SearchStatus? status,
    SearchType? searchType,
    List<SearchResult>? searchResults,
    String? searchTerm,
    int? currentPage,
    int? totalPages,
    int? totalResults,
    bool? isLoadingMore,
    bool? pageError,
  }) {
    return SearchState(
      status: status ?? this.status,
      searchType: searchType ?? this.searchType,
      searchResults: searchResults ?? this.searchResults,
      searchTerm: searchTerm ?? this.searchTerm,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalResults: totalResults ?? this.totalResults,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      pageError: pageError ?? this.pageError,
    );
  }
}

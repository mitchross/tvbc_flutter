enum SearchType { tv, movie }

extension SearchTypeX on SearchType {
  String get label => this == SearchType.tv ? 'TV' : 'Movie';
  String get path => this == SearchType.tv ? 'tv' : 'movie';
}

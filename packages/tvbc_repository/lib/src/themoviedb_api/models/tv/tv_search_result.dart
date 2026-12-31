class TvSearchResults {
  const TvSearchResults(
      {this.results,
      this.page = 1,
      this.totalPages = 1,
      this.totalResults = 0});
  final List<SearchResultItem>? results;
  final int page;
  final int totalPages;
  final int totalResults;

  factory TvSearchResults.fromJson(Map<String, dynamic> json) =>
      TvSearchResults(
        page: (json['page'] as num?)?.toInt() ?? 1,
        totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
        totalResults: (json['total_results'] as num?)?.toInt() ?? 0,
        results: (json['results'] as List?)?.map((e) {
          final m = e as Map<String, dynamic>;
          return SearchResultItem(
            id: m['id'] as int?,
            title: m['name'] as String?,
            posterPath: m['poster_path'] as String?,
            backdropPath: m['backdrop_path'] as String?,
            voteAverage: (m['vote_average'] as num?)?.toDouble(),
            firstAirDate: m['first_air_date'] as String?,
          );
        }).toList(),
      );
}

class SearchResultItem {
  const SearchResultItem({
    this.id,
    this.title,
    this.posterPath,
    this.backdropPath,
    this.voteAverage,
    this.firstAirDate,
  });
  final int? id;
  final String? title;
  final String? posterPath;
  final String? backdropPath;
  final double? voteAverage;
  final String? firstAirDate;
}

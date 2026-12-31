import '../tv/tv_search_result.dart';

class MovieSearchResults {
  const MovieSearchResults(
      {this.results,
      this.page = 1,
      this.totalPages = 1,
      this.totalResults = 0});
  final List<SearchResultItem>? results;
  final int page;
  final int totalPages;
  final int totalResults;

  factory MovieSearchResults.fromJson(Map<String, dynamic> json) =>
      MovieSearchResults(
        page: (json['page'] as num?)?.toInt() ?? 1,
        totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
        totalResults: (json['total_results'] as num?)?.toInt() ?? 0,
        results: (json['results'] as List?)?.map((e) {
          final m = e as Map<String, dynamic>;
          return SearchResultItem(
            id: m['id'] as int?,
            title: m['title'] as String?,
            posterPath: m['poster_path'] as String?,
            backdropPath: m['backdrop_path'] as String?,
            voteAverage: (m['vote_average'] as num?)?.toDouble(),
            firstAirDate: m['release_date'] as String?,
          );
        }).toList(),
      );
}

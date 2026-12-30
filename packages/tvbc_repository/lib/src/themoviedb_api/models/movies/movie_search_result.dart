import '../tv/tv_search_result.dart';

class MovieSearchResults {
  const MovieSearchResults({this.results});
  final List<SearchResultItem>? results;

  factory MovieSearchResults.fromJson(Map<String, dynamic> json) =>
      MovieSearchResults(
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

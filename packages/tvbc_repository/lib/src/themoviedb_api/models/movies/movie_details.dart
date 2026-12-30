import '../common/genre.dart';

class MovieDetails {
  const MovieDetails({
    this.backdropPath,
    this.genres,
    this.id,
    this.overview,
    this.posterPath,
    this.releaseDate,
    this.runtime,
    this.title,
    this.voteAverage,
    this.voteCount,
  });

  final String? backdropPath;
  final List<Genre>? genres;
  final int? id;
  final String? overview;
  final String? posterPath;
  final String? releaseDate;
  final int? runtime;
  final String? title;
  final double? voteAverage;
  final int? voteCount;

  factory MovieDetails.fromJson(Map<String, dynamic> json) => MovieDetails(
        backdropPath: json['backdrop_path'] as String?,
        id: json['id'] as int?,
        overview: json['overview'] as String?,
        posterPath: json['poster_path'] as String?,
        releaseDate: json['release_date'] as String?,
        runtime: json['runtime'] as int?,
        title: json['title'] as String?,
        voteAverage: (json['vote_average'] as num?)?.toDouble(),
        voteCount: json['vote_count'] as int?,
        genres: (json['genres'] as List?)
            ?.map((e) => Genre.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

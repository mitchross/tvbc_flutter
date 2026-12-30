class TvShowDetails {
  TvShowDetails({
    this.backdropPath,
    this.episodeRunTime,
    this.firstAirDate,
    this.genres,
    this.id,
    this.name,
    this.numberOfEpisodes,
    this.numberOfSeasons,
    this.overview,
    this.posterPath,
    this.seasons,
    this.voteAverage,
    this.voteCount,
  });

  final String? backdropPath;
  final List<int>? episodeRunTime;
  final String? firstAirDate;
  final List<Genre>? genres;
  final int? id;
  final String? name;
  final int? numberOfEpisodes;
  final int? numberOfSeasons;
  final String? overview;
  final String? posterPath;
  final List<Season>? seasons;
  final double? voteAverage;
  final int? voteCount;

  factory TvShowDetails.fromJson(Map<String, dynamic> json) => TvShowDetails(
        backdropPath: json['backdrop_path'] as String?,
        episodeRunTime: (json['episode_run_time'] as List?)
            ?.map((e) => (e as num).toInt())
            .toList(),
        firstAirDate: json['first_air_date'] as String?,
        genres: (json['genres'] as List?)
            ?.map((e) => Genre.fromJson(e as Map<String, dynamic>))
            .toList(),
        id: json['id'] as int?,
        name: json['name'] as String?,
        numberOfEpisodes: json['number_of_episodes'] as int?,
        numberOfSeasons: json['number_of_seasons'] as int?,
        overview: json['overview'] as String?,
        posterPath: json['poster_path'] as String?,
        seasons: (json['seasons'] as List?)
            ?.map((e) => Season.fromJson(e as Map<String, dynamic>))
            .toList(),
        voteAverage: (json['vote_average'] as num?)?.toDouble(),
        voteCount: json['vote_count'] as int?,
      );
}

class Genre {
  const Genre({this.id, this.name});
  final int? id;
  final String? name;
  factory Genre.fromJson(Map<String, dynamic> json) =>
      Genre(id: json['id'] as int?, name: json['name'] as String?);
}

class Season {
  const Season({
    this.airDate,
    this.episodeCount,
    this.id,
    this.name,
    this.overview,
    this.posterPath,
    this.seasonNumber,
  });
  final String? airDate;
  final int? episodeCount;
  final int? id;
  final String? name;
  final String? overview;
  final String? posterPath;
  final int? seasonNumber;

  factory Season.fromJson(Map<String, dynamic> json) => Season(
        airDate: json['air_date'] as String?,
        episodeCount: json['episode_count'] as int?,
        id: json['id'] as int?,
        name: json['name'] as String?,
        overview: json['overview'] as String?,
        posterPath: json['poster_path'] as String?,
        seasonNumber: json['season_number'] as int?,
      );
}

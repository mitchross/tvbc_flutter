part of 'showdetails_cubit.dart';

enum DetailsStatus { loading, success, failure }

class ShowdetailsState extends Equatable {
  const ShowdetailsState({
    this.status = DetailsStatus.loading,
    this.searchType = SearchType.tv,
    this.tvDetails,
    this.movieDetails,
    this.cast,
    this.streaming,
    this.selectedSeason = 0,
    this.bingeTime,
    this.episodeCount,
    this.runtime,
    this.seasonTotals = const {},
    this.seasonEpisodeCounts = const {},
    this.missingSeasons = const [],
    this.totalMinutes,
    this.fineTuneBingeTime,
    this.hasCommercials = false,
    this.openingCreditTime = 0,
    this.closingCreditTime = 0,
  });

  final DetailsStatus status;
  final SearchType searchType;
  final TvShowDetails? tvDetails;
  final MovieDetails? movieDetails;
  final CastResponse? cast;
  final WatchProviders? streaming;
  final int selectedSeason;
  final String? bingeTime;
  final int? episodeCount;
  final int? runtime;
  final Map<int, int> seasonTotals;
  final Map<int, int> seasonEpisodeCounts;
  final List<int> missingSeasons;
  final int? totalMinutes;
  final String? fineTuneBingeTime;
  final bool hasCommercials;
  final int openingCreditTime;
  final int closingCreditTime;

  @override
  List<Object?> get props => [
        status,
        searchType,
        tvDetails,
        movieDetails,
        cast,
        streaming,
        selectedSeason,
        bingeTime,
        episodeCount,
        runtime,
        seasonTotals,
        seasonEpisodeCounts,
        missingSeasons,
        totalMinutes,
        fineTuneBingeTime,
        hasCommercials,
        openingCreditTime,
        closingCreditTime,
      ];

  ShowdetailsState copyWith({
    DetailsStatus? status,
    SearchType? searchType,
    TvShowDetails? tvDetails,
    MovieDetails? movieDetails,
    CastResponse? cast,
    WatchProviders? streaming,
    int? selectedSeason,
    String? bingeTime,
    int? episodeCount,
    int? runtime,
    Map<int, int>? seasonTotals,
    Map<int, int>? seasonEpisodeCounts,
    List<int>? missingSeasons,
    int? totalMinutes,
    String? fineTuneBingeTime,
    bool clearFineTune = false,
    bool? hasCommercials,
    int? openingCreditTime,
    int? closingCreditTime,
  }) {
    return ShowdetailsState(
      status: status ?? this.status,
      searchType: searchType ?? this.searchType,
      tvDetails: tvDetails ?? this.tvDetails,
      movieDetails: movieDetails ?? this.movieDetails,
      cast: cast ?? this.cast,
      streaming: streaming ?? this.streaming,
      selectedSeason: selectedSeason ?? this.selectedSeason,
      bingeTime: bingeTime ?? this.bingeTime,
      episodeCount: episodeCount ?? this.episodeCount,
      runtime: runtime ?? this.runtime,
      seasonTotals: seasonTotals ?? this.seasonTotals,
      seasonEpisodeCounts: seasonEpisodeCounts ?? this.seasonEpisodeCounts,
      missingSeasons: missingSeasons ?? this.missingSeasons,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      fineTuneBingeTime:
          clearFineTune ? null : (fineTuneBingeTime ?? this.fineTuneBingeTime),
      hasCommercials: hasCommercials ?? this.hasCommercials,
      openingCreditTime: openingCreditTime ?? this.openingCreditTime,
      closingCreditTime: closingCreditTime ?? this.closingCreditTime,
    );
  }
}

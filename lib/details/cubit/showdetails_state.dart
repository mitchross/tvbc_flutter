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
    this.seasonAverages = const {},
    this.missingSeasons = const [],
    this.partialSeasons = const [],
    this.totalMinutes,
    this.fineTuneBingeTime,
    this.hasCommercials = false,
    this.openingCreditTime = 0,
    this.closingCreditTime = 0,
    this.dailyMinutes = 60,
    this.viewingDays,
    this.failedSeasons = const [],
    this.adjustedMinutes,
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
  final Map<int, int> seasonAverages;
  final List<int> missingSeasons;
  final List<int> partialSeasons;
  final int? totalMinutes;
  final String? fineTuneBingeTime;
  final bool hasCommercials;
  final int openingCreditTime;
  final int closingCreditTime;
  final int dailyMinutes;
  final int? viewingDays;
  final List<int> failedSeasons;
  final int? adjustedMinutes;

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
        seasonAverages,
        missingSeasons,
        partialSeasons,
        totalMinutes,
        fineTuneBingeTime,
        hasCommercials,
        openingCreditTime,
        closingCreditTime,
        dailyMinutes,
        viewingDays,
        failedSeasons,
        adjustedMinutes,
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
    Map<int, int>? seasonAverages,
    List<int>? missingSeasons,
    List<int>? partialSeasons,
    int? totalMinutes,
    String? fineTuneBingeTime,
    bool clearFineTune = false,
    bool clearBingeTime = false,
    bool clearEpisodeCount = false,
    bool clearViewingDays = false,
    bool? hasCommercials,
    int? openingCreditTime,
    int? closingCreditTime,
    int? dailyMinutes,
    int? viewingDays,
    List<int>? failedSeasons,
    int? adjustedMinutes,
  }) {
    return ShowdetailsState(
      status: status ?? this.status,
      searchType: searchType ?? this.searchType,
      tvDetails: tvDetails ?? this.tvDetails,
      movieDetails: movieDetails ?? this.movieDetails,
      cast: cast ?? this.cast,
      streaming: streaming ?? this.streaming,
      selectedSeason: selectedSeason ?? this.selectedSeason,
      bingeTime: clearBingeTime ? null : (bingeTime ?? this.bingeTime),
      episodeCount: clearEpisodeCount ? null : (episodeCount ?? this.episodeCount),
      runtime: runtime ?? this.runtime,
      seasonTotals: seasonTotals ?? this.seasonTotals,
      seasonEpisodeCounts: seasonEpisodeCounts ?? this.seasonEpisodeCounts,
      seasonAverages: seasonAverages ?? this.seasonAverages,
      missingSeasons: missingSeasons ?? this.missingSeasons,
      partialSeasons: partialSeasons ?? this.partialSeasons,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      fineTuneBingeTime:
          clearFineTune ? null : (fineTuneBingeTime ?? this.fineTuneBingeTime),
      hasCommercials: hasCommercials ?? this.hasCommercials,
      openingCreditTime: openingCreditTime ?? this.openingCreditTime,
      closingCreditTime: closingCreditTime ?? this.closingCreditTime,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      viewingDays: clearViewingDays ? null : (viewingDays ?? this.viewingDays),
      failedSeasons: failedSeasons ?? this.failedSeasons,
      adjustedMinutes: adjustedMinutes ?? this.adjustedMinutes,
    );
  }
}

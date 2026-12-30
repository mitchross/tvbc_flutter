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
  final JustWatchResponse? streaming;
  final int selectedSeason;
  final String? bingeTime;
  final int? episodeCount;
  final int? runtime;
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
    JustWatchResponse? streaming,
    int? selectedSeason,
    String? bingeTime,
    int? episodeCount,
    int? runtime,
    String? fineTuneBingeTime,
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
      fineTuneBingeTime: fineTuneBingeTime ?? this.fineTuneBingeTime,
      hasCommercials: hasCommercials ?? this.hasCommercials,
      openingCreditTime: openingCreditTime ?? this.openingCreditTime,
      closingCreditTime: closingCreditTime ?? this.closingCreditTime,
    );
  }
}

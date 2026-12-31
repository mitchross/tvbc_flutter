part of 'showdetails_cubit.dart';

enum DetailsStatus { loading, success, failure }

class ShowdetailsState extends Equatable {
  ShowdetailsState({
    this.status = DetailsStatus.loading,
    this.searchType = SearchType.tv,
    this.tvDetails,
    this.movieDetails,
    this.cast,
    this.streaming,
    this.seasons = const {},
    this.loadingSeasons = false,
    this.selectedSeason = 0,
    this.hasCommercials = false,
    this.openingCreditTime = 0,
    this.closingCreditTime = 0,
    this.dailyMinutes = 60,
  });

  final DetailsStatus status;
  final SearchType searchType;
  final TvShowDetails? tvDetails;
  final MovieDetails? movieDetails;
  final CastResponse? cast;
  final WatchProviders? streaming;
  final Map<int, SeasonDetails> seasons;
  final bool loadingSeasons;
  final int selectedSeason;
  final bool hasCommercials;
  final int openingCreditTime;
  final int closingCreditTime;
  final int dailyMinutes;

  late final List<int> seasonNumbers = (tvDetails?.seasons ?? [])
      .map((s) => s.seasonNumber ?? 0)
      .where((n) => n > 0)
      .toSet()
      .toList()
    ..sort();
  late final List<int> missingSeasons =
      seasonNumbers.where((n) => !seasons.containsKey(n)).toList();
  late final List<int> partialSeasons = seasonNumbers.where((n) {
    final rows = seasons[n]?.episodes;
    if (rows == null) return false;
    final expected = CalculatorUtils.episodeCountForSeason(tvDetails!, n);
    return rows.isEmpty ||
        (expected > 0 && rows.length != expected) ||
        rows.any((e) => (e.runtime ?? 0) <= 0);
  }).toList();

  late final List<Episode> _selected = [
    for (final n in seasonNumbers)
      if (selectedSeason == 0 || n == selectedSeason)
        for (final row in (seasons[n]?.episodes ?? <EpisodeRuntime>[]).indexed)
          if ((row.$2.runtime ?? 0) > 0)
            (
              season: n,
              number: row.$2.episodeNumber ?? row.$1 + 1,
              name: row.$2.name,
              minutes: row.$2.runtime!
            ),
  ]..sort((a, b) => a.season == b.season
      ? a.number.compareTo(b.number)
      : a.season.compareTo(b.season));

  late final int? totalMinutes = seasons.isEmpty
      ? null
      : CalculatorUtils.totalMinutesFromSeasons(seasons.values.toList());
  late final int _original = movieDetails?.runtime ??
      _selected.fold<int>(0, (sum, ep) => sum + ep.minutes);
  int? get episodeCount => _selected.isEmpty ? null : _selected.length;
  int? get runtime =>
      _selected.isEmpty ? movieDetails?.runtime : _original ~/ _selected.length;
  String? get bingeTime => _original > 0
      ? CalculatorUtils.totalBingeTimeFromMinutes(_original)
      : null;
  bool get fineTuned =>
      hasCommercials || openingCreditTime > 0 || closingCreditTime > 0;

  // Both pacing modes use the same adjusted episode lengths as the displayed total.
  late final List<Episode> episodes = [
    for (final e in _selected)
      (
        season: e.season,
        number: e.number,
        name: e.name,
        minutes: CalculatorUtils.fineTuneMinutesFromMinutes(
            totalMinutes: e.minutes,
            episodeCount: 1,
            openingCreditTime: openingCreditTime,
            closingCreditTime: closingCreditTime,
            hasCommercials: hasCommercials)
      ),
  ];
  late final int adjustedMinutes =
      episodes.fold<int>(0, (sum, e) => sum + e.minutes);
  String? get fineTuneBingeTime => fineTuned && _selected.isNotEmpty
      ? CalculatorUtils.totalBingeTimeFromMinutes(adjustedMinutes)
      : null;

  bool get canPlan {
    if (loadingSeasons || adjustedMinutes <= 0) return false;
    if (selectedSeason != 0) {
      return !missingSeasons.contains(selectedSeason) &&
          !partialSeasons.contains(selectedSeason);
    }
    return missingSeasons.isEmpty &&
        partialSeasons.isEmpty &&
        (tvDetails?.numberOfSeasons ?? 0) <= seasonNumbers.length;
  }

  int? get viewingDays => canPlan
      ? CalculatorUtils.viewingDaysForMinutes(adjustedMinutes, dailyMinutes)
      : null;

  @override
  List<Object?> get props => [
        status,
        searchType,
        tvDetails,
        movieDetails,
        cast,
        streaming,
        seasons,
        loadingSeasons,
        selectedSeason,
        hasCommercials,
        openingCreditTime,
        closingCreditTime,
        dailyMinutes,
      ];

  ShowdetailsState copyWith({
    CastResponse? cast,
    WatchProviders? streaming,
    Map<int, SeasonDetails>? seasons,
    bool? loadingSeasons,
    int? selectedSeason,
    bool? hasCommercials,
    int? openingCreditTime,
    int? closingCreditTime,
    int? dailyMinutes,
  }) =>
      ShowdetailsState(
        status: status,
        searchType: searchType,
        tvDetails: tvDetails,
        movieDetails: movieDetails,
        cast: cast ?? this.cast,
        streaming: streaming ?? this.streaming,
        seasons: seasons ?? this.seasons,
        loadingSeasons: loadingSeasons ?? this.loadingSeasons,
        selectedSeason: selectedSeason ?? this.selectedSeason,
        hasCommercials: hasCommercials ?? this.hasCommercials,
        openingCreditTime: openingCreditTime ?? this.openingCreditTime,
        closingCreditTime: closingCreditTime ?? this.closingCreditTime,
        dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      );
}

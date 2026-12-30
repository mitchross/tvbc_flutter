import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../calculator_utils.dart';

part 'showdetails_state.dart';

class ShowdetailsCubit extends Cubit<ShowdetailsState> {
  ShowdetailsCubit(this._repository,
      {required this.id, required this.searchType})
      : super(ShowdetailsState(searchType: searchType));

  final TvbcRepository _repository;
  final String id;
  final SearchType searchType;

  Future<void> load() async {
    emit(ShowdetailsState(searchType: searchType));
    try {
      if (searchType == SearchType.tv) {
        final results = await Future.wait([
          _repository.getShowById(id),
          _repository.getCast(id, SearchType.tv),
        ]);
        final details = results[0] as TvShowDetails?;
        if (details == null) throw Exception('No details');
        final providers = await _fetchProviders();
        // Fetch every regular season with bounded concurrency (2 at a time).
        final seasonNumbers =
            CalculatorUtils.regularSeasons(details).map((s) => s.seasonNumber!).toList();
        final seasonDetails = <SeasonDetails>[];
        for (var i = 0; i < seasonNumbers.length; i += 2) {
          final batch = seasonNumbers.skip(i).take(2).toList();
          final fetched = await Future.wait(batch.map((n) async {
            try {
              return await _repository.getSeasonDetails(id, n);
            } catch (_) {
              return null;
            }
          }).toList());
          seasonDetails.addAll(fetched.whereType<SeasonDetails>());
        }
        final totals = <int, int>{};
        for (final s in seasonDetails) {
          totals[s.seasonNumber!] = CalculatorUtils.seasonMinutes(s);
        }
        final totalMinutes = CalculatorUtils.totalMinutesFromSeasons(seasonDetails);
        final average = CalculatorUtils.averageFromSeasons(seasonDetails);
        emit(ShowdetailsState(
          status: DetailsStatus.success,
          searchType: SearchType.tv,
          tvDetails: details,
          cast: results[1] as CastResponse?,
          streaming: providers,
          bingeTime: CalculatorUtils.totalBingeTimeFromMinutes(totalMinutes),
          episodeCount: CalculatorUtils.totalEpisodeCount(details),
          runtime: average,
          seasonTotals: totals,
          totalMinutes: totalMinutes,
        ));
      } else {
        final results = await Future.wait([
          _repository.getMovieById(id),
          _repository.getCast(id, SearchType.movie),
        ]);
        final details = results[0] as MovieDetails?;
        if (details == null) throw Exception('No details');
        final providers = await _fetchProviders();
        emit(ShowdetailsState(
          status: DetailsStatus.success,
          searchType: SearchType.movie,
          movieDetails: details,
          cast: results[1] as CastResponse?,
          streaming: providers,
          bingeTime: CalculatorUtils.movieBingeTime(details),
          runtime: details.runtime,
        ));
      }
    } on Exception {
      emit(ShowdetailsState(
          status: DetailsStatus.failure, searchType: searchType));
    }
  }

  Future<WatchProviders?> _fetchProviders() async {
    try {
      return await _repository.getWatchProviders(id, searchType);
    } catch (_) {
      return null;
    }
  }

  void applyFineTune({
    required bool hasCommercials,
    required int openingCreditTime,
    required int closingCreditTime,
  }) {
    final state = this.state;
    if (state.tvDetails == null || state.runtime == null) return;
    final episodes = state.selectedSeason == 0
        ? CalculatorUtils.totalEpisodeCount(state.tvDetails!)
        : CalculatorUtils.episodeCountForSeason(
            state.tvDetails!, state.selectedSeason);
    emit(state.copyWith(
      hasCommercials: hasCommercials,
      openingCreditTime: openingCreditTime,
      closingCreditTime: closingCreditTime,
      fineTuneBingeTime: CalculatorUtils.fineTuneBingeTime(
        totalEpisodes: episodes,
        runtime: state.runtime!,
        openingCreditTime: openingCreditTime,
        closingCreditTime: closingCreditTime,
        hasCommercials: hasCommercials,
      ),
    ));
  }

  void resetFineTune() {
    emit(state.copyWith(
      hasCommercials: false,
      openingCreditTime: 0,
      closingCreditTime: 0,
      fineTuneBingeTime: null,
    ));
  }

  void selectSeason(int seasonNumber) {
    final state = this.state;
    if (state.tvDetails == null || seasonNumber == 0) {
      if (state.totalMinutes != null) {
        emit(state.copyWith(
          selectedSeason: 0,
          bingeTime: CalculatorUtils.totalBingeTimeFromMinutes(state.totalMinutes!),
          episodeCount: CalculatorUtils.totalEpisodeCount(state.tvDetails!),
        ));
      } else {
        emit(state.copyWith(
          selectedSeason: 0,
          bingeTime: CalculatorUtils.totalBingeTime(state.tvDetails!),
          episodeCount: CalculatorUtils.totalEpisodeCount(state.tvDetails!),
        ));
      }
      return;
    }
    final minutes = state.seasonTotals[seasonNumber];
    if (minutes != null) {
      emit(state.copyWith(
        selectedSeason: seasonNumber,
        bingeTime: CalculatorUtils.totalBingeTimeFromMinutes(minutes),
        episodeCount: CalculatorUtils.episodeCountForSeason(
            state.tvDetails!, seasonNumber),
      ));
    } else {
      emit(state.copyWith(
        selectedSeason: seasonNumber,
        bingeTime: CalculatorUtils.seasonBingeTime(state.tvDetails!, seasonNumber),
        episodeCount: CalculatorUtils.episodeCountForSeason(
            state.tvDetails!, seasonNumber),
      ));
    }
  }
}

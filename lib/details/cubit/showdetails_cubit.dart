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
        final streaming = await _fetchStreamingFor(details.name);
        emit(ShowdetailsState(
          status: DetailsStatus.success,
          searchType: SearchType.tv,
          tvDetails: details,
          cast: results[1] as CastResponse?,
          streaming: streaming,
          bingeTime: CalculatorUtils.totalBingeTime(details),
          episodeCount: CalculatorUtils.totalEpisodeCount(details),
          runtime: CalculatorUtils.averageRuntime(details.episodeRunTime),
        ));
      } else {
        final results = await Future.wait([
          _repository.getMovieById(id),
          _repository.getCast(id, SearchType.movie),
        ]);
        final details = results[0] as MovieDetails?;
        if (details == null) throw Exception('No details');
        final streaming = await _fetchStreamingFor(details.title);
        emit(ShowdetailsState(
          status: DetailsStatus.success,
          searchType: SearchType.movie,
          movieDetails: details,
          cast: results[1] as CastResponse?,
          streaming: streaming,
          bingeTime: CalculatorUtils.movieBingeTime(details),
          runtime: details.runtime,
        ));
      }
    } on Exception {
      emit(ShowdetailsState(
          status: DetailsStatus.failure, searchType: searchType));
    }
  }

  Future<JustWatchResponse?> _fetchStreamingFor(String? title) async {
    if (title == null || title.isEmpty) return null;
    try {
      final response = await _repository.getStreamingSources(title);
      if (response == null || response.items == null) return null;
      final matched = response.items!
          .where((item) =>
              item.title?.toLowerCase().contains(title.toLowerCase()) == true)
          .toList();
      if (matched.isEmpty) return null;
      return JustWatchResponse(items: matched);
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
      emit(state.copyWith(
        selectedSeason: 0,
        bingeTime: CalculatorUtils.totalBingeTime(state.tvDetails!),
        episodeCount: CalculatorUtils.totalEpisodeCount(state.tvDetails!),
      ));
    } else {
      emit(state.copyWith(
        selectedSeason: seasonNumber,
        bingeTime:
            CalculatorUtils.seasonBingeTime(state.tvDetails!, seasonNumber),
        episodeCount: CalculatorUtils.episodeCountForSeason(
            state.tvDetails!, seasonNumber),
      ));
    }
  }
}

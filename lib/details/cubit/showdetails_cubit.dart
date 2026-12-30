import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../calculator_utils.dart';

part 'showdetails_state.dart';

class ShowdetailsCubit extends Cubit<ShowdetailsState> {
  ShowdetailsCubit(this._repository, {required this.id, required this.searchType})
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
        emit(ShowdetailsState(
          status: DetailsStatus.success,
          searchType: SearchType.tv,
          tvDetails: details,
          cast: results[1] as CastResponse?,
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
        emit(ShowdetailsState(
          status: DetailsStatus.success,
          searchType: SearchType.movie,
          movieDetails: details,
          cast: results[1] as CastResponse?,
          bingeTime: CalculatorUtils.movieBingeTime(details),
          runtime: details.runtime,
        ));
      }
    } on Exception {
      emit(ShowdetailsState(status: DetailsStatus.failure, searchType: searchType));
    }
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
        bingeTime: CalculatorUtils.seasonBingeTime(state.tvDetails!, seasonNumber),
        episodeCount: CalculatorUtils.episodeCountForSeason(
            state.tvDetails!, seasonNumber),
      ));
    }
  }
}

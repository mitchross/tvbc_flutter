import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../calculator_utils.dart';
import '../evening_plan.dart';

part 'showdetails_state.dart';

class ShowdetailsCubit extends Cubit<ShowdetailsState> {
  ShowdetailsCubit(this._repository,
      {required this.id, required this.searchType})
      : super(ShowdetailsState(searchType: searchType));

  final TvbcRepository _repository;
  final String id;
  final SearchType searchType;
  int _generation = 0;

  Future<void> load() async {
    if (isClosed) return;
    final generation = ++_generation;
    emit(ShowdetailsState(searchType: searchType));
    try {
      final tv = searchType == SearchType.tv
          ? await _repository.getShowById(id)
          : null;
      final movie = searchType == SearchType.movie
          ? await _repository.getMovieById(id)
          : null;
      if (isClosed || generation != _generation) return;
      emit(ShowdetailsState(
        searchType: searchType,
        status: DetailsStatus.success,
        tvDetails: tv,
        movieDetails: movie,
        loadingSeasons: tv != null,
      ));
      unawaited(_optional(_repository.getCast,
          (cast) => state.copyWith(cast: cast), generation));
      unawaited(_optional(_repository.getWatchProviders,
          (offers) => state.copyWith(streaming: offers), generation));
      if (tv != null) await _fetchSeasons(state.seasonNumbers, generation);
    } on Exception {
      if (!isClosed && generation == _generation) {
        emit(ShowdetailsState(
            status: DetailsStatus.failure, searchType: searchType));
      }
    }
  }

  Future<void> _optional<T>(
    Future<T> Function(String, SearchType) fetch,
    ShowdetailsState Function(T) update,
    int generation,
  ) async {
    try {
      final result = await fetch(id, searchType);
      if (!isClosed && generation == _generation) emit(update(result));
    } on Exception {
      // Optional metadata must never replace a usable calculation with an error.
    }
  }

  Future<void> _fetchSeasons(List<int> numbers, int generation) async {
    final data = Map.of(state.seasons);
    for (var i = 0; i < numbers.length; i += 2) {
      if (isClosed || generation != _generation) return;
      await Future.wait(numbers.skip(i).take(2).map((n) async {
        try {
          final season = await _repository.getSeasonDetails(id, n);
          if (season.seasonNumber == n) data[n] = season;
        } on Exception {
          // A missing map entry leaves this season available for retry.
        }
      }));
    }
    if (!isClosed && generation == _generation) {
      emit(state.copyWith(seasons: data, loadingSeasons: false));
    }
  }

  Future<void> retryMissingSeasons() async {
    if (isClosed || state.loadingSeasons || state.missingSeasons.isEmpty) {
      return;
    }
    final missing = state.missingSeasons;
    emit(state.copyWith(loadingSeasons: true));
    await _fetchSeasons(missing, _generation);
  }

  void selectSeason(int number) {
    if (number == 0 || state.seasonNumbers.contains(number)) {
      emit(state.copyWith(selectedSeason: number));
    }
  }

  void applyFineTune({
    required bool hasCommercials,
    required int openingCreditTime,
    required int closingCreditTime,
  }) {
    if (state.tvDetails == null) return;
    emit(state.copyWith(
      hasCommercials: hasCommercials,
      openingCreditTime: openingCreditTime,
      closingCreditTime: closingCreditTime,
    ));
  }

  void resetFineTune() => applyFineTune(
        hasCommercials: false,
        openingCreditTime: 0,
        closingCreditTime: 0,
      );

  void setDailyMinutes(int minutes) {
    if (minutes > 0) emit(state.copyWith(dailyMinutes: minutes));
  }
}

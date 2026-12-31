import 'dart:async';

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
    if (isClosed) return;
    emit(ShowdetailsState(searchType: searchType));
    try {
      if (searchType == SearchType.tv) {
        final details = await _repository.getShowById(id);
        if (details == null) throw Exception('No details');
        final castFuture = _safeCast(SearchType.tv);
        final providersFuture = _fetchProviders();
        final seasonNumbers = CalculatorUtils.regularSeasons(details)
            .map((s) => s.seasonNumber!)
            .toList();
        final seasonDetails = <SeasonDetails>[];
        final missing = <int>[];
        for (var i = 0; i < seasonNumbers.length; i += 2) {
          final batch = seasonNumbers.skip(i).take(2).toList();
          final fetched = await Future.wait(batch.map((n) async {
            try {
              return await _repository.getSeasonDetails(id, n);
            } catch (_) {
              return null;
            }
          }).toList());
          for (var j = 0; j < batch.length; j++) {
            final s = fetched[j];
            if (s == null) {
              missing.add(batch[j]);
            } else {
              seasonDetails.add(s);
            }
          }
        }
        final totals = <int, int>{};
        final counts = <int, int>{};
        final seasonAverages = <int, int>{};
        final partial = <int>[];
        for (final s in seasonDetails) {
          if (s.seasonNumber != null) {
            totals[s.seasonNumber!] = CalculatorUtils.seasonMinutes(s);
            final known = s.episodes.where((e) => (e.runtime ?? 0) > 0).length;
            counts[s.seasonNumber!] = known;
            final meta =
                CalculatorUtils.episodeCountForSeason(details, s.seasonNumber!);
            if (s.episodes.isEmpty ||
                known != s.episodes.length ||
                (meta > 0 && s.episodes.length != meta)) {
              partial.add(s.seasonNumber!);
            }
            if (known > 0) {
              seasonAverages[s.seasonNumber!] =
                  totals[s.seasonNumber!]! ~/ known;
            }
          }
        }
        final knownEpisodes = counts.values.fold(0, (sum, v) => sum + v);
        final hasTotals = totals.isNotEmpty && knownEpisodes > 0;
        final totalMinutes = hasTotals
            ? CalculatorUtils.totalMinutesFromSeasons(seasonDetails)
            : null;
        final average = hasTotals
            ? CalculatorUtils.averageFromSeasons(seasonDetails)
            : null;
        emit(ShowdetailsState(
          status: DetailsStatus.success,
          searchType: SearchType.tv,
          tvDetails: details,
          cast: null,
          streaming: null,
          bingeTime: totalMinutes == null
              ? null
              : CalculatorUtils.totalBingeTimeFromMinutes(totalMinutes),
          episodeCount: hasTotals ? knownEpisodes : null,
          runtime: average,
          seasonTotals: totals,
          seasonEpisodeCounts: counts,
          seasonAverages: seasonAverages,
          missingSeasons: missing,
          partialSeasons: partial,
          totalMinutes: totalMinutes,
          viewingDays: hasTotals &&
                  totalMinutes != null &&
                  missing.isEmpty &&
                  partial.isEmpty
              ? CalculatorUtils.viewingDaysForMinutes(totalMinutes, 60)
              : null,
          adjustedMinutes: totalMinutes,
        ));
        if (!isClosed)
          unawaited(_resolveOptionalData(castFuture, providersFuture));
      } else {
        final details = await _repository.getMovieById(id);
        if (details == null) throw Exception('No details');
        final castFuture = _safeCast(SearchType.movie);
        final providersFuture = _fetchProviders();
        emit(ShowdetailsState(
          status: DetailsStatus.success,
          searchType: SearchType.movie,
          movieDetails: details,
          cast: null,
          streaming: null,
          bingeTime: (details.runtime ?? 0) > 0
              ? CalculatorUtils.movieBingeTime(details)
              : null,
          runtime: details.runtime,
        ));
        if (!isClosed)
          unawaited(_resolveOptionalData(castFuture, providersFuture));
      }
    } on Exception {
      if (!isClosed) {
        emit(ShowdetailsState(
            status: DetailsStatus.failure, searchType: searchType));
      }
    }
  }

  Future<WatchProviders?> _fetchProviders() async {
    try {
      return await _repository.getWatchProviders(id, searchType);
    } catch (_) {
      return null;
    }
  }

  Future<CastResponse?> _safeCast(SearchType type) async {
    try {
      return await _repository.getCast(id, type);
    } catch (_) {
      return null;
    }
  }

  Future<void> _applyOptionalData(Future<CastResponse?> castFuture,
      Future<WatchProviders?> providersFuture) async {
    final cast = await castFuture;
    final providers = await providersFuture;
    if (isClosed) return;
    emit(state.copyWith(cast: cast, streaming: providers));
  }

  Future<void> _resolveOptionalData(Future<CastResponse?> castFuture,
      Future<WatchProviders?> providersFuture) async {
    if (isClosed) return;
    await _applyOptionalData(castFuture, providersFuture);
  }

  int? _minutesFor(int season) {
    if (season == 0) return state.totalMinutes;
    return state.seasonTotals[season];
  }

  int _episodesFor(int season) {
    if (season == 0) {
      if (state.seasonEpisodeCounts.isNotEmpty) {
        return state.seasonEpisodeCounts.values.fold(0, (a, b) => a + b);
      }
      return state.tvDetails == null
          ? 0
          : CalculatorUtils.totalEpisodeCount(state.tvDetails!);
    }
    return state.seasonEpisodeCounts[season] ??
        (state.tvDetails == null
            ? 0
            : CalculatorUtils.episodeCountForSeason(state.tvDetails!, season));
  }

  String? _fineTuneFor(int season,
      {int? openingCreditTime, int? closingCreditTime, bool? hasCommercials}) {
    final minutes = _adjustedMinutesFor(season,
        openingCreditTime: openingCreditTime,
        closingCreditTime: closingCreditTime,
        hasCommercials: hasCommercials);
    if (minutes == null) return null;
    return CalculatorUtils.totalBingeTimeFromMinutes(minutes);
  }

  int? _adjustedMinutesFor(int season,
      {int? openingCreditTime, int? closingCreditTime, bool? hasCommercials}) {
    final minutes = _minutesFor(season);
    if (minutes == null) return null;
    final episodes = _episodesFor(season);
    if (episodes == 0) return null;
    final hasAdjustments = (hasCommercials ?? state.hasCommercials) ||
        (openingCreditTime ?? state.openingCreditTime) > 0 ||
        (closingCreditTime ?? state.closingCreditTime) > 0;
    if (!hasAdjustments) return minutes;
    return CalculatorUtils.fineTuneMinutesFromMinutes(
      totalMinutes: minutes,
      episodeCount: episodes,
      openingCreditTime: openingCreditTime ?? state.openingCreditTime,
      closingCreditTime: closingCreditTime ?? state.closingCreditTime,
      hasCommercials: hasCommercials ?? state.hasCommercials,
    );
  }

  void _recomputePlanner() {
    if (state.searchType != SearchType.tv || state.tvDetails == null) return;
    if (state.selectedSeason != 0 &&
        state.partialSeasons.contains(state.selectedSeason)) {
      emit(state.copyWith(clearViewingDays: true));
      return;
    }
    if (state.selectedSeason == 0 &&
        (state.missingSeasons.isNotEmpty || state.partialSeasons.isNotEmpty)) {
      emit(state.copyWith(clearViewingDays: true));
      return;
    }
    final minutes = _adjustedMinutesFor(state.selectedSeason);
    if (minutes == null || state.dailyMinutes <= 0) {
      emit(state.copyWith(clearViewingDays: true));
      return;
    }
    emit(state.copyWith(
      viewingDays:
          CalculatorUtils.viewingDaysForMinutes(minutes, state.dailyMinutes),
      adjustedMinutes: minutes,
    ));
  }

  void applyFineTune({
    required bool hasCommercials,
    required int openingCreditTime,
    required int closingCreditTime,
  }) {
    if (state.tvDetails == null) return;
    final withState = state.copyWith(
      hasCommercials: hasCommercials,
      openingCreditTime: openingCreditTime,
      closingCreditTime: closingCreditTime,
    );
    final hadAdjustments =
        hasCommercials || openingCreditTime > 0 || closingCreditTime > 0;
    final fineTune = hadAdjustments
        ? _fineTuneFor(state.selectedSeason,
            openingCreditTime: openingCreditTime,
            closingCreditTime: closingCreditTime,
            hasCommercials: hasCommercials)
        : null;
    if (fineTune == null) {
      emit(withState.copyWith(clearFineTune: true));
      _recomputePlanner();
      return;
    }
    emit(withState.copyWith(fineTuneBingeTime: fineTune));
    _recomputePlanner();
  }

  void setDailyMinutes(int minutesPerDay) {
    if (minutesPerDay <= 0) return;
    emit(state.copyWith(dailyMinutes: minutesPerDay));
    _recomputePlanner();
  }

  void resetFineTune() {
    final state = this.state;
    if (state.tvDetails == null) return;
    emit(state.copyWith(
      hasCommercials: false,
      openingCreditTime: 0,
      closingCreditTime: 0,
      clearFineTune: true,
    ));
    _recomputePlanner();
  }

  Future<void> retryMissingSeasons() async {
    if (state.tvDetails == null) return;
    final prev = state;
    await load();
    if (isClosed) return;
    if (prev.selectedSeason != 0) {
      emit(state.copyWith(
        selectedSeason: prev.selectedSeason,
        runtime: state.seasonAverages[prev.selectedSeason],
        hasCommercials: prev.hasCommercials,
        openingCreditTime: prev.openingCreditTime,
        closingCreditTime: prev.closingCreditTime,
        dailyMinutes: prev.dailyMinutes,
      ));
    } else {
      emit(state.copyWith(
        hasCommercials: prev.hasCommercials,
        openingCreditTime: prev.openingCreditTime,
        closingCreditTime: prev.closingCreditTime,
        dailyMinutes: prev.dailyMinutes,
      ));
    }
    // Reapply season selection after reload.
    if (prev.selectedSeason != 0) {
      final minutes = state.seasonTotals[prev.selectedSeason];
      final known = state.seasonEpisodeCounts[prev.selectedSeason] ?? 0;
      if (minutes != null && minutes > 0 && known > 0) {
        final hasAdj = prev.hasCommercials ||
            prev.openingCreditTime > 0 ||
            prev.closingCreditTime > 0;
        emit(state.copyWith(
          bingeTime: CalculatorUtils.totalBingeTimeFromMinutes(minutes),
          episodeCount: known,
          fineTuneBingeTime: hasAdj
              ? _fineTuneFor(prev.selectedSeason,
                  openingCreditTime: prev.openingCreditTime,
                  closingCreditTime: prev.closingCreditTime,
                  hasCommercials: prev.hasCommercials)
              : null,
          clearFineTune: !hasAdj,
        ));
      }
    }
    _recomputePlanner();
  }

  void selectSeason(int seasonNumber) {
    final state = this.state;
    if (state.tvDetails == null) return;
    if (seasonNumber == 0) {
      if (state.totalMinutes != null) {
        final hasAdjustments = state.hasCommercials ||
            state.openingCreditTime > 0 ||
            state.closingCreditTime > 0;
        emit(state.copyWith(
          selectedSeason: 0,
          bingeTime:
              CalculatorUtils.totalBingeTimeFromMinutes(state.totalMinutes!),
          episodeCount: _episodesFor(0),
          runtime: state.seasonTotals.isNotEmpty &&
                  (state.seasonEpisodeCounts.values.fold(0, (a, b) => a + b)) >
                      0
              ? state.totalMinutes! ~/
                  (state.seasonEpisodeCounts.values.fold(0, (a, b) => a + b))
              : null,
          fineTuneBingeTime: hasAdjustments ? _fineTuneFor(0) : null,
          clearFineTune: !hasAdjustments,
        ));
      } else {
        emit(state.copyWith(
          selectedSeason: 0,
          clearBingeTime: true,
          clearFineTune: true,
          clearEpisodeCount: true,
          clearViewingDays: true,
        ));
      }
      _recomputePlanner();
      return;
    }
    final minutes = state.seasonTotals[seasonNumber];
    final knownCount = state.seasonEpisodeCounts[seasonNumber] ?? 0;
    if (minutes != null && minutes > 0 && knownCount > 0) {
      final hasAdjustments = state.hasCommercials ||
          state.openingCreditTime > 0 ||
          state.closingCreditTime > 0;
      emit(state.copyWith(
        selectedSeason: seasonNumber,
        bingeTime: CalculatorUtils.totalBingeTimeFromMinutes(minutes),
        episodeCount: state.seasonEpisodeCounts[seasonNumber] ??
            CalculatorUtils.episodeCountForSeason(
                state.tvDetails!, seasonNumber),
        runtime: state.seasonAverages[seasonNumber],
        fineTuneBingeTime: hasAdjustments ? _fineTuneFor(seasonNumber) : null,
        clearFineTune: !hasAdjustments,
      ));
    } else {
      emit(state.copyWith(
        selectedSeason: seasonNumber,
        clearBingeTime: true,
        clearFineTune: true,
        clearEpisodeCount: true,
        viewingDays: null,
      ));
    }
    _recomputePlanner();
  }
}

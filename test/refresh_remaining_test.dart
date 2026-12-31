import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_flutter/details/cubit/showdetails_cubit.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import 'partial_runtime_test.dart'
    show SeasonFixture, adjust, loadFixture, showDetails;

class MovieFixture extends SeasonFixture {
  MovieFixture({this.minutes, this.failCast = false});
  final int? minutes;
  final bool failCast;

  @override
  Future<MovieDetails> getMovieById(String id) async =>
      MovieDetails(title: 'Test movie', runtime: minutes);

  @override
  Future<CastResponse> getCast(String id, SearchType type) async {
    if (failCast) throw Exception('Optional cast request failed');
    return super.getCast(id, type);
  }
}

class PendingExtra extends SeasonFixture {
  PendingExtra(this.cast);
  final bool cast;
  final gate = Completer<void>();

  @override
  Future<CastResponse> getCast(String id, SearchType type) async {
    if (cast) await gate.future;
    return super.getCast(id, type);
  }

  @override
  Future<WatchProviders> getWatchProviders(String id, SearchType type) async {
    if (!cast) await gate.future;
    return const WatchProviders();
  }
}

ShowdetailsCubit create(SeasonFixture repo, SearchType type) {
  final c = ShowdetailsCubit(repo, id: '1', searchType: type);
  addTearDown(c.close);
  return c;
}

void main() {
  test('All restores the weighted average after selecting a season', () async {
    final c = await loadFixture(SeasonFixture());
    expect(c.state.runtime, 46);
    c.selectSeason(1);
    expect(c.state.runtime, 41);
    c.selectSeason(0);
    expect(c.state.runtime, 46);
  });

  test('Movie runtime survives an optional cast failure', () async {
    final c =
        create(MovieFixture(minutes: 148, failCast: true), SearchType.movie);
    await c.load();
    expect(c.state.status, DetailsStatus.success);
    expect(c.state.runtime, 148);
  });

  testWidgets('A movie without a runtime says Runtime unavailable',
      (tester) async {
    final c = create(MovieFixture(), SearchType.movie);
    await c.load();
    expect(c.state.status, DetailsStatus.success);
    await showDetails(tester, c);
    expect(find.textContaining('Runtime unavailable'), findsOneWidget);
  });

  for (final cast in [true, false]) {
    test(
        'TV totals appear before a slow ${cast ? "cast" : "provider"} request completes',
        () async {
      final repo = PendingExtra(cast);
      final c = create(repo, SearchType.tv);
      final loading = c.load();
      try {
        await Future<void>.delayed(Duration.zero);
        expect(c.state.totalMinutes, 232);
        expect(c.state.status, DetailsStatus.success);
      } finally {
        repo.gate.complete();
        await loading;
      }
    });
  }

  test('Navigating away while cast loads causes no state error', () async {
    final repo = PendingExtra(true);
    final c = ShowdetailsCubit(repo, id: '1', searchType: SearchType.tv);
    final loading = c.load();
    await Future<void>.delayed(Duration.zero);
    await c.close();
    repo.gate.complete();
    await expectLater(loading, completes);
  });

  test(
      'Successful missing season retry preserves season, credits and daily budget',
      () async {
    final failed = {2};
    final c = await loadFixture(SeasonFixture(fail: failed));
    c.selectSeason(1);
    adjust(c);
    c.setDailyMinutes(30);
    failed.clear();
    c.retryMissingSeasons();
    await Future<void>.delayed(Duration.zero);
    expect(c.state.missingSeasons, isEmpty);
    expect(c.state.totalMinutes, 232);
    expect(c.state.selectedSeason, 1);
    expect(c.state.openingCreditTime, 1);
    expect(c.state.dailyMinutes, 30);
    expect(c.state.viewingDays, 3);
  });
}

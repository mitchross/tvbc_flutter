import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_flutter/details/evening_plan.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import 'partial_runtime_test.dart' show SeasonFixture, adjust, loadFixture;

final thursday = DateTime(2026, 12, 31, 22);
Episode episode(int number, int minutes, {int season = 1}) =>
    (season: season, number: number, name: null, minutes: minutes);

class MixedLength extends SeasonFixture {
  @override
  Future<SeasonDetails> getSeasonDetails(String id, int seasonNumber) async {
    if (seasonNumber != 1) return super.getSeasonDetails(id, seasonNumber);
    return SeasonDetails.fromJson({
      'season_number': 1,
      'episodes': [
        {'episode_number': 2, 'runtime': 60, 'name': 'Finale'},
        {'episode_number': 1, 'runtime': 30, 'name': 'Pilot'},
      ],
    });
  }
}

void main() {
  test('Breaking Bad at one hour per night takes 50 or 62 nights', () {
    final seasons = [
      [59, 49, 49, 49, 49, 49, 48],
      [...List.filled(12, 48), 47],
      List.filled(13, 48),
      [...List.filled(12, 48), 43],
      [...List.filled(15, 49), 42],
    ];
    final episodes = [
      for (final s in seasons.indexed)
        for (final e in s.$2.indexed) episode(e.$1 + 1, e.$2, season: s.$1 + 1),
    ];
    EveningPlan plan(bool whole) => EveningPlan.build(episodes,
        start: thursday, dailyMinutes: 60, whole: whole);
    final clock = plan(false);
    final credits = plan(true);
    expect(credits.nights, hasLength(62));
    expect(credits.nights.first.minutes, 59);
    expect(credits.nights.expand((n) => n.segments).map((s) => s.episode),
        episodes);
    expect(credits.finish, DateTime(2027, 3, 2));
    expect(clock.nights, hasLength(50));
    expect(clock.nights.first.segments.last.to, 1);
    expect(clock.nights[1].segments.first.from, 1);
    expect(clock.nights.last.minutes, 55);
    for (final result in [credits, clock]) {
      expect(result.nights.fold<int>(0, (sum, n) => sum + n.minutes), 2995);
    }
  });

  test('Off days and longer weekends preserve order across seasons and years',
      () {
    final result = EveningPlan.build(
        [episode(1, 45), episode(2, 70), episode(1, 20, season: 2)],
        start: thursday,
        dailyMinutes: 45,
        whole: true,
        overrides: {DateTime.thursday: 0, DateTime.saturday: 90});
    expect(result.nights.map((n) => n.date),
        [DateTime(2027, 1, 1), DateTime(2027, 1, 2)]);
    expect(result.nights.last.minutes, 90);
    expect(result.nights.last.segments.last.episode.season, 2);
  });

  test('An oversized episode blocks the finish and cannot be silently skipped',
      () {
    final episodes = [episode(1, 40), episode(2, 61), episode(3, 10)];
    final result = EveningPlan.build(episodes,
        start: thursday, dailyMinutes: 60, whole: true);
    expect(result.finish, isNull);
    expect(result.blockedBy, episodes[1]);
    expect(result.nights.single.minutes, 40);
    final closed = EveningPlan.build(episodes,
        start: thursday, dailyMinutes: 0, whole: false);
    expect(closed.nights, isEmpty);
    expect(closed.blockedBy, episodes.first);
  });

  test('A complete season works even when other seasons are missing', () async {
    final c = await loadFixture(SeasonFixture(fail: {2}));
    expect(c.state.canPlan, isFalse);
    c.selectSeason(1);
    expect(c.state.canPlan, isTrue);
    adjust(c);
    expect(c.state.episodes.map((e) => e.minutes), [39, 41]);
    c.selectSeason(2);
    expect(c.state.canPlan, isFalse);
    expect(c.state.adjustedMinutes, 0);
    expect(c.state.runtime, isNull);
  });

  test('Episode names, exact order, commercial and credit adjustments agree',
      () async {
    final c = await loadFixture(MixedLength());
    c.selectSeason(1);
    c.applyFineTune(
        hasCommercials: true, openingCreditTime: 1, closingCreditTime: 1);
    expect(c.state.episodes.first.name, 'Pilot');
    expect(c.state.episodes.map((e) => e.minutes), [20, 43]);
    expect(c.state.fineTuneBingeTime, '0d 1h 3m');
    c.resetFineTune();
    expect(c.state.adjustedMinutes, 90);
    expect(c.state.episodes.map((e) => e.minutes), [30, 60]);
  });
}

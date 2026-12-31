import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_repository/tvbc_repository.dart';
import 'partial_runtime_test.dart' show SeasonFixture, adjust, loadFixture;
import 'unknown_season_test.dart' show UnknownSeason;

class FailedCast extends SeasonFixture {
  @override
  Future<CastResponse> getCast(String id, SearchType type) async =>
      throw Exception('Cast unavailable');
}

class ShortSeason extends SeasonFixture {
  @override
  Future<SeasonDetails> getSeasonDetails(String id, int seasonNumber) async {
    if (seasonNumber != 2) return super.getSeasonDetails(id, seasonNumber);
    return SeasonDetails(seasonNumber: 2, episodes: [
      EpisodeRuntime(episodeNumber: 1, runtime: 30),
      EpisodeRuntime(episodeNumber: 2, runtime: 40)
    ]);
  }
}

void main() {
  test('A failed cast request must leave exact TV minutes usable', () async {
    final c = await loadFixture(FailedCast());
    expect(c.state.totalMinutes, 232);
  });

  test('Missing season hides the series planner', () async {
    final c = await loadFixture(SeasonFixture(fail: {2}));
    expect(c.state.viewingDays, isNull);
  });

  test('Partial season stays unplanned after adjusting credits', () async {
    final c = await loadFixture(SeasonFixture(missingRuntime: true));
    c.selectSeason(1);
    adjust(c);
    expect(c.state.viewingDays, isNull);
  });

  test('Selecting an unknown season clears previous viewing days', () async {
    final c = await loadFixture(UnknownSeason(false));
    c.selectSeason(1);
    expect(c.state.viewingDays, 2);
    c.selectSeason(2);
    expect(c.state.viewingDays, isNull);
  });

  test('Two returned episodes out of three make season 2 incomplete', () async {
    final c = await loadFixture(ShortSeason());
    expect(c.state.partialSeasons, contains(2));
  });

  test('The displayed average follows the selected season', () async {
    final c = await loadFixture(SeasonFixture());
    c.selectSeason(1);
    expect(c.state.runtime, 41);
    c.selectSeason(2);
    expect(c.state.runtime, 50);
  });
}

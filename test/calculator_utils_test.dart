import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import 'package:tvbc_flutter/details/calculator_utils.dart';

void main() {
  test('totalBingeTime matches Kotlin CalculatorUtils', () {
    final details = TvShowDetails(
      episodeRunTime: [42, 42],
      seasons: [
        const Season(seasonNumber: 1, episodeCount: 24),
        const Season(seasonNumber: 2, episodeCount: 22),
      ],
    );
    // 42 min * 46 episodes = 1932 min = 1d 8h 12m
    expect(CalculatorUtils.totalBingeTime(details), '1d 8h 12m');
    expect(CalculatorUtils.averageRuntime([30, 60]), 45);
    expect(CalculatorUtils.seasonBingeTime(details, 1), '0d 16h 48m');
  });

  test('convertToDaysHoursMins', () {
    expect(CalculatorUtils.convertToDaysHoursMins(3 * 1440 + 14 * 60),
        '3d 14h 0m');
    expect(CalculatorUtils.convertToDaysHoursMins(0), '0d 0h 0m');
  });

  test('fineTuneBingeTime commercial preset and credit floor', () {
    // 30 min, commercials -> 22, minus 2+1 credits = 19 * 10 = 190 min = 0d 3h 10m
    expect(
        CalculatorUtils.fineTuneBingeTime(
            totalEpisodes: 10,
            runtime: 30,
            openingCreditTime: 2,
            closingCreditTime: 1,
            hasCommercials: true),
        '0d 3h 10m');
    // No credits -> 30 * 2 = 60 min
    expect(
        CalculatorUtils.fineTuneBingeTime(
            totalEpisodes: 2,
            runtime: 30,
            openingCreditTime: 0,
            closingCreditTime: 0,
            hasCommercials: false),
        '0d 1h 0m');
    // Excess credits clamp to 0
    expect(
        CalculatorUtils.fineTuneBingeTime(
            totalEpisodes: 5,
            runtime: 30,
            openingCreditTime: 20,
            closingCreditTime: 20,
            hasCommercials: false),
        '0d 0h 0m');
  });

  test('season totals from episode runtimes: Breaking Bad 2995 minutes', () {
    SeasonDetails season(int n, List<int> runtimes) => SeasonDetails(
        seasonNumber: n,
        episodes: [
          for (var i = 0; i < runtimes.length; i++)
            EpisodeRuntime(episodeNumber: i + 1, runtime: runtimes[i]),
        ]);
    final seasons = [
      season(1, [59, 49, 49, 49, 49, 49, 48]), // 352
      season(2, [...List.filled(12, 48), 47]), // 623
      season(3, List.filled(13, 48)), // 624
      season(4, [...List.filled(12, 48), 43]), // 619
      season(5, [...List.filled(15, 49), 42]), // 777
    ];
    expect(CalculatorUtils.seasonMinutes(seasons[0]), 352);
    expect(CalculatorUtils.totalMinutesFromSeasons(seasons), 2995);
    expect(CalculatorUtils.totalBingeTimeFromMinutes(2995), '2d 1h 55m');
  });

  test('fineTuneFromMinutes: Breaking Bad 2995 - 62 = 2933', () {
    expect(
        CalculatorUtils.fineTuneFromMinutes(
            totalMinutes: 2995,
            episodeCount: 62,
            openingCreditTime: 1,
            closingCreditTime: 0,
            hasCommercials: false),
        '2d 0h 53m');
    expect(
        CalculatorUtils.fineTuneFromMinutes(
            totalMinutes: 352,
            episodeCount: 7,
            openingCreditTime: 1,
            closingCreditTime: 0,
            hasCommercials: false),
        '0d 5h 45m');
  });

  test('numberOfSeasons drops Specials season', () {
    final details = TvShowDetails(seasons: [
      const Season(seasonNumber: 0, name: 'Specials'),
      const Season(seasonNumber: 1, episodeCount: 10),
    ]);
    expect(CalculatorUtils.numberOfSeasons(details), 1);
    expect(CalculatorUtils.totalEpisodeCount(details), 10);
  });
}

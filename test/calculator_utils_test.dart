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
    expect(CalculatorUtils.convertToDaysHoursMins(3 * 1440 + 14 * 60), '3d 14h 0m');
    expect(CalculatorUtils.convertToDaysHoursMins(0), '0d 0h 0m');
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

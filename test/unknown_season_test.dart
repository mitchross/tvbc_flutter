import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import 'partial_runtime_test.dart'
    show SeasonFixture, adjust, loadFixture, showDetails;

class UnknownSeason extends SeasonFixture {
  UnknownSeason(this.empty);
  final bool empty;

  @override
  Future<SeasonDetails> getSeasonDetails(String id, int seasonNumber) async {
    if (seasonNumber == 1) return super.getSeasonDetails(id, seasonNumber);
    return SeasonDetails(
      seasonNumber: seasonNumber,
      episodes: [
        if (!empty)
          for (var i = 1; i <= 3; i++)
            EpisodeRuntime(episodeNumber: i, runtime: null)
      ],
    );
  }
}

void main() {
  for (final empty in [false, true]) {
    final response = empty ? 'empty episode list' : 'all runtimes null';
    testWidgets('Selecting season with $response clears prior time',
        (tester) async {
      final c = await loadFixture(UnknownSeason(empty));
      c.selectSeason(1);
      adjust(c);
      await showDetails(tester, c);
      expect(find.text('0d 1h 20m'), findsOneWidget);
      final second = find.text('Season 2');
      await tester.ensureVisible(second);
      await tester.pumpAndSettle();
      await tester.tap(second);
      await tester.pumpAndSettle();
      expect(c.state.selectedSeason, 2);
      expect(find.text('0d 1h 20m'), findsNothing,
          reason: 'Season 2 must not inherit the adjusted Season 1 time.');
      expect(find.text('0d 0h 0m'), findsNothing,
          reason: 'No known runtime is different from zero minutes.');
      expect(
          find.textContaining(RegExp(
              'unavailable|incomplete|missing|unknown|partial|not available|retry',
              caseSensitive: false)),
          findsWidgets);
      c.selectSeason(1);
      await tester.pumpAndSettle();
      expect(find.text('0d 1h 20m'), findsOneWidget);
    });
  }
}

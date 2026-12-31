import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_flutter/details/cubit/showdetails_cubit.dart';
import 'package:tvbc_flutter/details/view/details_view2.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

class SeasonFixture extends TvbcRepository {
  SeasonFixture({this.fail = const {}, this.missingRuntime = false});
  final Set<int> fail;
  final bool missingRuntime;

  @override
  Future<TvShowDetails> getShowById(String id) async => TvShowDetails(
        name: 'Season test',
        seasons: const [
          Season(seasonNumber: 1, episodeCount: 2),
          Season(seasonNumber: 2, episodeCount: 3),
        ],
      );

  @override
  Future<CastResponse> getCast(String id, SearchType type) async =>
      const CastResponse(castList: []);

  @override
  Future<WatchProviders> getWatchProviders(String id, SearchType type) async =>
      throw Exception('Providers unavailable');

  @override
  Future<SeasonDetails> getSeasonDetails(String id, int seasonNumber) async {
    if (fail.contains(seasonNumber)) throw Exception('Season unavailable');
    final minutes = seasonNumber == 1
        ? <int?>[40, missingRuntime ? null : 42]
        : <int?>[51, 50, 49];
    return SeasonDetails(
      seasonNumber: seasonNumber,
      episodes: [
        for (var i = 0; i < minutes.length; i++)
          EpisodeRuntime(episodeNumber: i + 1, runtime: minutes[i]),
      ],
    );
  }
}

Future<ShowdetailsCubit> loadFixture(SeasonFixture repo) async {
  final c = ShowdetailsCubit(repo, id: '1', searchType: SearchType.tv);
  addTearDown(c.close);
  await c.load();
  expect(c.state.status, DetailsStatus.success);
  return c;
}

void adjust(ShowdetailsCubit c) => c.applyFineTune(
    openingCreditTime: 1, closingCreditTime: 0, hasCommercials: false);

Future<void> showDetails(WidgetTester tester, ShowdetailsCubit c) async {
  await tester.pumpWidget(MaterialApp(
      home: BlocProvider.value(value: c, child: const DetailsView2())));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Complete seasons switch and reset even if providers fail',
      (tester) async {
    final c = await loadFixture(SeasonFixture());
    await showDetails(tester, c);
    expect(find.text('0d 3h 52m'), findsOneWidget);
    adjust(c);
    await tester.pumpAndSettle();
    expect(find.text('0d 3h 47m'), findsOneWidget);
    for (final step in [
      ('Season 1', '0d 1h 20m'),
      ('Season 2', '0d 2h 27m'),
      ('All seasons', '0d 3h 47m'),
      ('Reset fine-tune', '0d 3h 52m')
    ]) {
      final button = find.text(step.$1);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(step.$2), findsOneWidget);
    }
  });

  test('Partial series subtracts credits only from the two known episodes',
      () async {
    final c = await loadFixture(SeasonFixture(fail: {2}));
    expect(c.state.totalMinutes, 82);
    adjust(c);
    expect(c.state.fineTuneBingeTime, '0d 1h 20m');
  });

  testWidgets('Switching to a failed season clears the previous adjusted time',
      (tester) async {
    final c = await loadFixture(SeasonFixture(fail: {2}));
    c.selectSeason(1);
    adjust(c);
    await showDetails(tester, c);
    expect(find.text('0d 1h 20m'), findsOneWidget);
    c.selectSeason(2);
    await tester.pumpAndSettle();
    expect(find.text('0d 1h 20m'), findsNothing);
  });

  for (final allFailed in [false, true]) {
    testWidgets(
        allFailed
            ? 'All season requests failed: show unavailable'
            : 'Null episode runtime: mark minutes incomplete', (tester) async {
      final c = await loadFixture(SeasonFixture(
          fail: allFailed ? {1, 2} : {}, missingRuntime: !allFailed));
      await showDetails(tester, c);
      expect(
          find.textContaining(RegExp(
              'incomplete|missing|unavailable|unknown|partial|estimated|not available|retry|could not load',
              caseSensitive: false)),
          findsWidgets);
    });
  }
}

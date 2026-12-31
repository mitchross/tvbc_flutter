import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import 'package:tvbc_flutter/details/view/details_view2.dart';
import 'package:tvbc_flutter/details/cubit/showdetails_cubit.dart';

class FakeRepository extends TvbcRepository {
  @override
  Future<TvShowDetails> getShowById(String id) async => TvShowDetails(
        id: 1396,
        name: 'Breaking Bad',
        firstAirDate: '2008-01-20',
        genres: [const Genre(id: 18, name: 'Drama')],
        seasons: [
          const Season(seasonNumber: 1, episodeCount: 7),
          const Season(seasonNumber: 2, episodeCount: 13),
        ],
      );

  @override
  Future<CastResponse> getCast(String id, SearchType type) async =>
      const CastResponse(castList: []);

  @override
  Future<SeasonDetails> getSeasonDetails(String id, int seasonNumber) async {
    if (seasonNumber == 1) {
      return SeasonDetails(
        seasonNumber: 1,
        episodes: [
          for (final r in [59, 49, 49, 49, 49, 49, 48])
            EpisodeRuntime(episodeNumber: 0, runtime: r),
        ],
      );
    }
    return SeasonDetails(
      seasonNumber: 2,
      episodes: [
        for (var i = 0; i < 13; i++)
          EpisodeRuntime(episodeNumber: i + 1, runtime: i < 12 ? 48 : 47),
      ],
    );
  }

  @override
  Future<WatchProviders> getWatchProviders(String id, SearchType type) async =>
      const WatchProviders(
        flatrate: [WatchProviderOffer(providerName: 'Netflix')],
        buy: [WatchProviderOffer(providerName: 'Amazon Video')],
      );
}

void main() {
  testWidgets('Breaking Bad details show exact total and fine-tune', (tester) async {
    final cubit = ShowdetailsCubit(FakeRepository(), id: '1396', searchType: SearchType.tv);
    await tester.pumpWidget(MaterialApp(home: BlocProvider<ShowdetailsCubit>.value(
      value: cubit,
      child: const DetailsView2(),
    )));
    await cubit.load();
    await tester.pumpAndSettle();
    expect(find.text('2d 0h 53m'), findsNothing);
    // Two seasons in fake: 352 + 623 = 975 -> 0d 16h 15m
    expect(find.text('0d 16h 15m'), findsOneWidget);
    cubit.close();
  });
}

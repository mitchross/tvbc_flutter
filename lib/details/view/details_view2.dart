import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../../details/cubit/showdetails_cubit.dart';
import '../calculator_utils.dart';

/// Details screen — wired to [ShowdetailsCubit] (Kotlin parity: binge time,
/// per-season recalculation, cast, streaming sources).
class DetailsView2 extends StatelessWidget {
  const DetailsView2({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShowdetailsCubit, ShowdetailsState>(
      builder: (context, state) {
        if (state.status == DetailsStatus.loading) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (state.status == DetailsStatus.failure ||
            (state.tvDetails == null && state.movieDetails == null)) {
          return const Scaffold(
              body: Center(child: Text('Could not load details')));
        }
        final isTv = state.searchType == SearchType.tv;
        final title = isTv
            ? state.tvDetails?.name
            : state.movieDetails?.title;
        final backdrop = isTv
            ? state.tvDetails?.backdropPath
            : state.movieDetails?.backdropPath;
        final poster = isTv
            ? state.tvDetails?.posterPath
            : state.movieDetails?.posterPath;
        final overview = isTv
            ? state.tvDetails?.overview
            : state.movieDetails?.overview;
        final year = isTv
            ? CalculatorUtils.yearFrom(state.tvDetails?.firstAirDate)
            : CalculatorUtils.yearFrom(state.movieDetails?.releaseDate);
        final category = isTv
            ? CalculatorUtils.firstGenre(state.tvDetails!)
            : '';
        final seasons = state.tvDetails?.seasons ?? [];

        return Scaffold(
          appBar: AppBar(title: Text(title ?? 'Details')),
          body: ListView(
            children: [
              if (backdrop != null)
                Image.network(
                  CalculatorUtils.posterUrl(backdrop, large: true),
                  height: 300,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      SizedBox(height: 200, child: _bingeCard(state, poster)),
                )
              else
                _bingeCard(state, poster),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title ?? '',
                        style: Theme.of(context).textTheme.headlineMedium),
                    Text('$year  $category'),
                    if (state.bingeTime != null) ...[
                      const SizedBox(height: 8),
                      Text('TOTAL BINGE TIME',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(state.bingeTime!,
                          style: Theme.of(context).textTheme.headlineSmall),
                      if (state.episodeCount != null)
                        Text('${state.episodeCount} episodes'),
                    ],
                    if (isTv && seasons.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Seasons', style: Theme.of(context).textTheme.titleLarge),
                      SizedBox(
                        height: 140,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: seasons.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return GestureDetector(
                                onTap: () => context
                                    .read<ShowdetailsCubit>()
                                    .selectSeason(0),
                                child: const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: Text('All seasons'),
                                ),
                              );
                            }
                            final season = seasons[index - 1];
                            return GestureDetector(
                              onTap: () => context
                                  .read<ShowdetailsCubit>()
                                  .selectSeason(
                                      season.seasonNumber ?? 0),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  children: [
                                    if (season.posterPath != null)
                                      Image.network(
                                        CalculatorUtils.posterUrl(
                                            season.posterPath),
                                        height: 100,
                                        width: 70,
                                        fit: BoxFit.cover,
                                      ),
                                    Text('Season ${season.seasonNumber ?? ''}'),
                                    Text('${season.episodeCount ?? 0} episodes'),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    if ((state.cast?.castList ?? []).isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Cast',
                          style: Theme.of(context).textTheme.titleLarge),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.cast!.castList!.length,
                          itemBuilder: (context, index) {
                            final member = state.cast!.castList![index];
                            return Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                children: [
                                  if (member.profilePath != null)
                                    Image.network(
                                      CalculatorUtils.posterUrl(
                                          member.profilePath),
                                      height: 80,
                                      width: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  Text(member.name ?? ''),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    if (overview != null && overview.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(overview, textAlign: TextAlign.justify),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bingeCard(ShowdetailsState state, String? poster) {
    return const SizedBox.shrink();
  }
}

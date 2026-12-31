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
        final title = isTv ? state.tvDetails?.name : state.movieDetails?.title;
        final backdrop = isTv
            ? state.tvDetails?.backdropPath
            : state.movieDetails?.backdropPath;
        final poster =
            isTv ? state.tvDetails?.posterPath : state.movieDetails?.posterPath;
        final overview =
            isTv ? state.tvDetails?.overview : state.movieDetails?.overview;
        final year = isTv
            ? CalculatorUtils.yearFrom(state.tvDetails?.firstAirDate)
            : CalculatorUtils.yearFrom(state.movieDetails?.releaseDate);
        final category = isTv
            ? CalculatorUtils.firstGenre(state.tvDetails!)
            : CalculatorUtils.firstGenreForMovie(state.movieDetails!);
        final seasons = isTv && state.tvDetails != null
            ? CalculatorUtils.regularSeasons(state.tvDetails!)
            : <Season>[];

        return Scaffold(
          body: ListView(
            children: [
              _hero(state, title, backdrop, poster, year, category),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.bingeTime != null) ...[
                      const SizedBox(height: 8),
                      Text('TOTAL BINGE TIME',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(state.fineTuneBingeTime ?? state.bingeTime!,
                          style: Theme.of(context).textTheme.headlineSmall),
                      if (state.fineTuneBingeTime != null &&
                          state.fineTuneBingeTime != state.bingeTime) ...[
                        Text('Original: ${state.bingeTime!}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                      if (state.runtime != null)
                        Text('Average runtime: ${state.runtime} min'),
                      if (state.episodeCount != null)
                        Text('${state.episodeCount} episodes'),
                    ] else ...[
                      Text('Runtime unavailable',
                          style: Theme.of(context).textTheme.titleLarge),
                    ],
                    if (isTv && state.viewingDays != null) ...[
                      const SizedBox(height: 16),
                      Text('Watch planner',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(
                          'At ${state.dailyMinutes} minutes a day, this takes ${state.viewingDays} days (pausing mid-episode allowed).'),
                      DropdownButton<int>(
                        value: state.dailyMinutes,
                        items: [30, 45, 60, 90, 120]
                            .map((v) => DropdownMenuItem(
                                value: v, child: Text('$v min/day')))
                            .toList(),
                        onChanged: (v) => v == null
                            ? null
                            : context
                                .read<ShowdetailsCubit>()
                                .setDailyMinutes(v),
                      ),
                    ],
                    if (state.missingSeasons.isNotEmpty)
                      Text('Incomplete totals — missing season '
                          '${state.missingSeasons.join(', ')} data'),
                    if (state.partialSeasons.isNotEmpty)
                      Text('Incomplete totals — partial season '
                          '${state.partialSeasons.join(', ')} data'),
                    if (isTv) ...[
                      const SizedBox(height: 16),
                      Text('Fine-tune',
                          style: Theme.of(context).textTheme.titleLarge),
                      SwitchListTile(
                        title: const Text(
                            'Commercials (30 min -> 22, 60 min -> 45)'),
                        value: state.hasCommercials,
                        onChanged: (value) =>
                            context.read<ShowdetailsCubit>().applyFineTune(
                                  hasCommercials: value,
                                  openingCreditTime: state.openingCreditTime,
                                  closingCreditTime: state.closingCreditTime,
                                ),
                      ),
                      ListTile(
                        title: const Text('Opening credits (min)'),
                        trailing: DropdownButton<int>(
                          value: state.openingCreditTime,
                          items: [0, 1, 2, 3, 4]
                              .map((v) =>
                                  DropdownMenuItem(value: v, child: Text('$v')))
                              .toList(),
                          onChanged: (v) =>
                              context.read<ShowdetailsCubit>().applyFineTune(
                                    hasCommercials: state.hasCommercials,
                                    openingCreditTime: v ?? 0,
                                    closingCreditTime: state.closingCreditTime,
                                  ),
                        ),
                      ),
                      ListTile(
                        title: const Text('Closing credits (min)'),
                        trailing: DropdownButton<int>(
                          value: state.closingCreditTime,
                          items: [0, 1, 2, 3, 4]
                              .map((v) =>
                                  DropdownMenuItem(value: v, child: Text('$v')))
                              .toList(),
                          onChanged: (v) =>
                              context.read<ShowdetailsCubit>().applyFineTune(
                                    hasCommercials: state.hasCommercials,
                                    openingCreditTime: state.openingCreditTime,
                                    closingCreditTime: v ?? 0,
                                  ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.read<ShowdetailsCubit>().resetFineTune(),
                        child: const Text('Reset fine-tune'),
                      ),
                    ],
                    if (state.streaming != null &&
                        !state.streaming!.isEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Streaming (US)',
                          style: Theme.of(context).textTheme.titleLarge),
                      Builder(builder: (context) {
                        final seen = <String>{};
                        final lines = <String>[];
                        void addCategory(
                            String label, List<WatchProviderOffer> offers) {
                          final names = <String>[];
                          for (final o in offers) {
                            final name = o.providerName;
                            if (name != null && seen.add(name)) names.add(name);
                          }
                          if (names.isNotEmpty)
                            lines.add('$label: ${names.join(', ')}');
                        }

                        addCategory('Subscription', state.streaming!.flatrate);
                        addCategory('Free', state.streaming!.free);
                        addCategory('Ads', state.streaming!.ads);
                        addCategory('Rent', state.streaming!.rent);
                        addCategory('Purchase', state.streaming!.buy);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final line in lines) Text(line),
                            const SizedBox(height: 8),
                            const Text('Data from JustWatch via TMDB.'),
                            const Text(
                                'This product uses the TMDB API but is not endorsed or certified by TMDB.'),
                          ],
                        );
                      }),
                    ],
                    if (isTv && seasons.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Seasons',
                          style: Theme.of(context).textTheme.titleLarge),
                      SizedBox(
                        height: 160,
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
                                  .selectSeason(season.seasonNumber ?? 0),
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
                                    Text(
                                        '${season.episodeCount ?? 0} episodes'),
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

  Widget _hero(ShowdetailsState state, String? title, String? backdrop,
      String? poster, String year, String category) {
    final art = backdrop ?? poster;
    return Stack(
      children: [
        SizedBox(
          height: 300,
          width: double.infinity,
          child: art == null
              ? const Center(child: Text('No poster available'))
              : Image.network(
                  CalculatorUtils.posterUrl(art, large: true),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Text('No poster available')),
                ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.65)],
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(title!,
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              Text('$year  $category',
                  style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bingeCard(ShowdetailsState state, String? poster) {
    if (poster == null || poster.isEmpty) {
      return const SizedBox(
          height: 200, child: Center(child: Text('No poster available')));
    }
    return SizedBox(
      height: 200,
      child: Image.network(
        CalculatorUtils.posterUrl(poster, large: true),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SizedBox(
            height: 200, child: Center(child: Text('No poster available'))),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../calculator_utils.dart';
import '../cubit/showdetails_cubit.dart';
import 'watch_planner.dart';

const _background = Color(0xff101115);
const _soft = Color(0xffbec0ca);

class DetailsView2 extends StatelessWidget {
  const DetailsView2({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShowdetailsCubit, ShowdetailsState>(
      builder: (context, state) {
        if (state.status != DetailsStatus.success) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
                child: state.status == DetailsStatus.loading
                    ? const CircularProgressIndicator()
                    : Column(mainAxisSize: MainAxisSize.min, children: [
                        const Text('Could not load details'),
                        TextButton(
                            onPressed: context.read<ShowdetailsCubit>().load,
                            child: const Text('Retry')),
                      ])),
          );
        }
        final tv = state.tvDetails;
        final movie = state.movieDetails;
        final rating = tv?.voteAverage ?? movie?.voteAverage;
        final overview = tv?.overview ?? movie?.overview;
        final theme = Theme.of(context);
        final scheme =
            ColorScheme.fromSeed(seedColor: amber, brightness: Brightness.dark)
                .copyWith(primary: amber, surface: _background);
        return Theme(
          data: theme.copyWith(
              colorScheme: scheme,
              scaffoldBackgroundColor: _background,
              sliderTheme: const SliderThemeData(
                  trackHeight: 4,
                  activeTrackColor: amber,
                  thumbColor: amber,
                  inactiveTrackColor: Colors.white24)),
          child: Scaffold(
            backgroundColor: _background,
            body: SafeArea(
                top: false,
                child: Center(
                    child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: SingleChildScrollView(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                        _Hero(
                          title: tv?.name ?? movie?.title ?? 'Details',
                          art: tv?.backdropPath ?? movie?.backdropPath,
                          poster: tv?.posterPath ?? movie?.posterPath,
                          year: CalculatorUtils.yearFrom(
                              tv?.firstAirDate ?? movie?.releaseDate),
                          genre: tv?.genres?.firstOrNull?.name ??
                              movie?.genres?.firstOrNull?.name,
                          rating: rating,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (tv != null &&
                                    state.seasonNumbers.isNotEmpty)
                                  _Seasons(state),
                                _Totals(state),
                                if (tv != null) ...[
                                  const Divider(
                                      height: 22, color: Colors.white12),
                                  WatchPlanner(state,
                                      key: const ValueKey('evenings')),
                                  if (state.canPlan)
                                    const Divider(
                                        height: 28, color: Colors.white12),
                                  _FineTune(state),
                                ],
                                if (state.streaming case final offers?
                                    when !offers.isEmpty)
                                  _Providers(offers),
                                if (overview != null &&
                                    overview.isNotEmpty) ...[
                                  const SizedBox(height: 24),
                                  const Text('Overview', style: _heading),
                                  const SizedBox(height: 8),
                                  Text(overview,
                                      style: const TextStyle(
                                          color: _soft,
                                          height: 1.5,
                                          fontSize: 15)),
                                ],
                                if (state.cast?.castList case final cast?
                                    when cast.isNotEmpty)
                                  _Cast(cast),
                              ]),
                        ),
                      ])),
                ))),
          ),
        );
      },
    );
  }
}

const _heading = TextStyle(fontSize: 19, fontWeight: FontWeight.w700);

class _Hero extends StatelessWidget {
  const _Hero(
      {required this.title,
      this.art,
      this.poster,
      required this.year,
      this.genre,
      this.rating});
  final String title;
  final String? art, poster, genre;
  final String year;
  final double? rating;

  @override
  Widget build(BuildContext context) {
    final hasArt = art?.isNotEmpty == true || poster?.isNotEmpty == true;
    Widget image(String? path) {
      if (path == null || path.isEmpty) return const SizedBox.shrink();
      return Image.network(CalculatorUtils.posterUrl(path, large: true),
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.4),
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) =>
              path == poster ? const SizedBox.shrink() : image(poster));
    }

    return Stack(children: [
      if (hasArt)
        Positioned.fill(child: image(art?.isNotEmpty == true ? art : poster)),
      const Positioned.fill(
          child: DecoratedBox(
              decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [
              0,
              .32,
              .6,
              .82,
              1
            ],
            colors: [
              Color(0x88000000),
              Colors.transparent,
              Color(0x66101115),
              Color(0xee101115),
              _background
            ]),
      ))),
      SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 20, 8),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (Navigator.of(context).canPop())
                  const BackButton(
                      style: ButtonStyle(
                          backgroundColor:
                              WidgetStatePropertyAll(Colors.black54))),
                const Spacer(),
                if ((rating ?? 0) > 0)
                  DecoratedBox(
                    decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        child: Row(children: [
                          const Icon(Icons.star_rounded,
                              color: amber, size: 18),
                          const SizedBox(width: 4),
                          Text(rating!.toStringAsFixed(1),
                              semanticsLabel:
                                  'Rating ${rating!.toStringAsFixed(1)} out of 10',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                        ])),
                  ),
              ]),
              SizedBox(
                  height: hasArt
                      ? (MediaQuery.sizeOf(context).height * .11)
                          .clamp(56, 136)
                          .toDouble()
                      : 12),
              Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 34,
                          height: 1.08,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.9,
                          shadows: [
                            Shadow(
                                color: Colors.black,
                                offset: Offset(0, 2),
                                blurRadius: 8)
                          ]))),
              Padding(
                  padding: const EdgeInsets.only(left: 9, top: 6),
                  child: Text(
                      [year, genre ?? '']
                          .where((v) => v.isNotEmpty)
                          .join('    ·    '),
                      style: const TextStyle(color: _soft, fontSize: 15))),
            ]),
          )),
    ]);
  }
}

class _Seasons extends StatelessWidget {
  const _Seasons(this.state);
  final ShowdetailsState state;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final n in [0, ...state.seasonNumbers])
            Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  showCheckmark: false,
                  label: Text(n == 0 ? 'All seasons' : 'Season $n'),
                  selected: n == state.selectedSeason,
                  selectedColor: amber,
                  backgroundColor: const Color(0xff202127),
                  side: BorderSide.none,
                  labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: n == state.selectedSeason ? _background : _soft),
                  onSelected: (_) =>
                      context.read<ShowdetailsCubit>().selectSeason(n),
                )),
        ]));
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.state);
  final ShowdetailsState state;
  @override
  Widget build(BuildContext context) {
    final value = state.fineTuneBingeTime ?? state.bingeTime;
    if (state.loadingSeasons && value == null) {
      return const Padding(
          padding: EdgeInsets.all(16), child: LinearProgressIndicator());
    }
    final count = state.episodeCount;
    return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value ?? 'Runtime unavailable',
              style: TextStyle(
                  fontSize: value == null ? 22 : 36,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  letterSpacing: -.9)),
          if (count != null)
            Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                    '$count ${count == 1 ? "episode" : "episodes"}   ·   ${state.runtime} min average',
                    style: const TextStyle(color: _soft, fontSize: 15))),
          if (state.fineTuneBingeTime != null)
            Text('Original  ${state.bingeTime}',
                style: const TextStyle(color: amber)),
          if (state.missingSeasons.isNotEmpty) ...[
            Text(
                'Incomplete totals · missing seasons ${state.missingSeasons.join(", ")}'),
            TextButton(
                onPressed: state.loadingSeasons
                    ? null
                    : context.read<ShowdetailsCubit>().retryMissingSeasons,
                child: Text(state.loadingSeasons
                    ? 'Retrying…'
                    : 'Retry missing seasons')),
          ],
          if (state.partialSeasons.isNotEmpty)
            Text(
                'Incomplete episode data in seasons ${state.partialSeasons.join(", ")}'),
          if ((state.tvDetails?.numberOfSeasons ?? 0) >
              state.seasonNumbers.length)
            const Text('Incomplete season list'),
        ]));
  }
}

class _FineTune extends StatelessWidget {
  const _FineTune(this.state);
  final ShowdetailsState state;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShowdetailsCubit>();
    void change({bool? ads, int? opening, int? closing}) => cubit.applyFineTune(
          hasCommercials: ads ?? state.hasCommercials,
          openingCreditTime: opening ?? state.openingCreditTime,
          closingCreditTime: closing ?? state.closingCreditTime,
        );
    return Column(children: [
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        shape: const Border(),
        title: const Text('Fine-tune', style: _heading),
        leading: const Icon(Icons.content_cut, size: 20),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Skip commercials'),
            subtitle: const Text('30 min becomes 22 · 60 min becomes 45'),
            value: state.hasCommercials,
            onChanged: (v) => change(ads: v),
          ),
          for (final opening in [true, false])
            Row(children: [
              Expanded(
                  child: Text(opening ? 'Opening credits' : 'Closing credits')),
              DropdownButton<int>(
                value:
                    opening ? state.openingCreditTime : state.closingCreditTime,
                items: [
                  for (int i = 0; i <= 4; i++)
                    DropdownMenuItem(value: i, child: Text('$i min'))
                ],
                onChanged: (v) =>
                    opening ? change(opening: v) : change(closing: v),
              ),
            ]),
        ],
      ),
      if (state.fineTuned)
        TextButton(
            onPressed: cubit.resetFineTune,
            child: const Text('Reset fine-tune')),
    ]);
  }
}

class _Providers extends StatelessWidget {
  const _Providers(this.offers);
  final WatchProviders offers;
  @override
  Widget build(BuildContext context) {
    final groups = {
      'Subscription': offers.flatrate,
      'Free': offers.free,
      'Ads': offers.ads,
      'Rent': offers.rent,
      'Purchase': offers.buy
    };
    return Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Streaming (US)', style: _heading),
          for (final group in groups.entries.where((g) => g.value.isNotEmpty))
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: '${group.key}   ',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(
                      text: group.value
                          .map((o) => o.providerName)
                          .whereType<String>()
                          .toSet()
                          .join(', '),
                      style: const TextStyle(color: _soft)),
                ]))),
          const SizedBox(height: 12),
          const Text(
              'Data from JustWatch via TMDB. This product uses the TMDB API but is not endorsed or certified by TMDB.',
              style: TextStyle(fontSize: 12, color: _soft)),
        ]));
  }
}

class _Cast extends StatelessWidget {
  const _Cast(this.cast);
  final List<CastMember> cast;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 22),
      const Text('Cast', style: _heading),
      const SizedBox(height: 12),
      SizedBox(
        height: 90 + 56 * MediaQuery.textScalerOf(context).scale(1),
        child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cast.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => SizedBox(
                width: 108,
                child: Column(children: [
                  ClipOval(
                      child: SizedBox.square(
                          dimension: 76,
                          child: cast[i].profilePath == null
                              ? const Icon(Icons.person_outline)
                              : Image.network(
                                  CalculatorUtils.posterUrl(
                                      cast[i].profilePath),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.person_outline)))),
                  const SizedBox(height: 6),
                  Text(cast[i].name ?? '',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  Text(cast[i].character ?? '',
                      style: const TextStyle(fontSize: 12, color: _soft),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ]))),
      ),
    ]);
  }
}

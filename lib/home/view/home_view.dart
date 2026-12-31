import 'package:flutter/material.dart' hide SearchBar;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../../details/view/details_page.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/search_result_card.dart';
import '../cubit/search_cubit.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            controller: _controller,
            hintText: 'Search TV shows or movies…',
            onSubmitted: (v) => context.read<SearchCubit>().search(v),
            onClear: () {
              _controller.clear();
              context.read<SearchCubit>().search('');
            },
          ),
        ),
        BlocBuilder<SearchCubit, SearchState>(
          buildWhen: (p, c) => p.searchType != c.searchType,
          builder: (context, state) => SegmentedButton<SearchType>(
            segments: const [
              ButtonSegment(
                  value: SearchType.tv,
                  label: Text('TV'),
                  icon: Icon(Icons.tv_outlined)),
              ButtonSegment(
                  value: SearchType.movie,
                  label: Text('Movies'),
                  icon: Icon(Icons.movie_outlined)),
            ],
            selected: {state.searchType},
            onSelectionChanged: (s) =>
                context.read<SearchCubit>().setType(s.first),
          ),
        ),
        Expanded(
          child: BlocBuilder<SearchCubit, SearchState>(
            builder: (context, state) {
              switch (state.status) {
                case SearchStatus.initial:
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Welcome to the Television Binge Calculator!\n\nSearch for a show or movie to begin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  );
                case SearchStatus.loading:
                  return const Center(child: CircularProgressIndicator());
                case SearchStatus.failure:
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.warning, color: Colors.redAccent),
                        const Text('Search failed. Check your connection.'),
                        TextButton(
                          onPressed: () => context.read<SearchCubit>().retry(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                case SearchStatus.success:
                  final results = state.searchResults ?? [];
                  if (results.isEmpty) {
                    return const Center(child: Text('No results'));
                  }
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth < 600 ? 2 : 4;
                      return CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.all(8),
                            sliver: SliverGrid.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                childAspectRatio: 0.62,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                              ),
                              itemCount: results.length,
                              itemBuilder: (context, index) {
                                final result = results[index];
                                return GestureDetector(
                                  onTap: () => Navigator.of(context).push(
                                    DetailsPage.route(
                                      id: result.id!,
                                      type: result.searchType,
                                    ),
                                  ),
                                  child: SearchResultCard(searchResult: result),
                                );
                              },
                            ),
                          ),
                          if (state.currentPage < state.totalPages ||
                              state.pageError)
                            SliverToBoxAdapter(
                              child: Center(
                                child: state.pageError
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text('Could not load more'),
                                          TextButton(
                                            onPressed: () => context
                                                .read<SearchCubit>()
                                                .loadMore(),
                                            child: const Text('Retry'),
                                          ),
                                        ],
                                      )
                                    : TextButton(
                                        onPressed: () => context
                                            .read<SearchCubit>()
                                            .loadMore(),
                                        child: const Text('Load more'),
                                      ),
                              ),
                            ),
                        ],
                      );
                    },
                  );
              }
            },
          ),
        ),
      ],
    );
  }
}

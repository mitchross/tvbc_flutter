import 'package:flutter/material.dart' hide SearchBar;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../../details/view/details_page.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/search_result_card.dart';
import '../cubit/search_cubit.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(15),
          child: SearchBar(
            onSubmitted: (value) => context.read<SearchCubit>().search(value,
                type: context.read<SearchCubit>().state.searchType),
          ),
        ),
        BlocBuilder<SearchCubit, SearchState>(
          buildWhen: (p, c) => p.searchType != c.searchType,
          builder: (context, state) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChoiceChip(
                label: const Text('TV'),
                selected: state.searchType == SearchType.tv,
                onSelected: (_) =>
                    context.read<SearchCubit>().setType(SearchType.tv),
              ),
              const SizedBox(width: 12),
              ChoiceChip(
                label: const Text('Movies'),
                selected: state.searchType == SearchType.movie,
                onSelected: (_) =>
                    context.read<SearchCubit>().setType(SearchType.movie),
              ),
            ],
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
                  return GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.45,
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
                  );
              }
            },
          ),
        ),
      ],
    );
  }
}

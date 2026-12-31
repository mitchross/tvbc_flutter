import 'package:flutter/material.dart';

import '../details/calculator_utils.dart';
import '../home/models/search_result.dart';

class SearchResultCard extends StatelessWidget {
  const SearchResultCard({super.key, this.searchResult});

  final SearchResult? searchResult;

  @override
  Widget build(BuildContext context) {
    final path = searchResult?.imageLink;
    final year = CalculatorUtils.yearFrom(searchResult?.firstAirDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: path == null || path.isEmpty
              ? const Center(child: Text('No poster available'))
              : Image.network(
                  CalculatorUtils.posterUrl(path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Text('No poster available')),
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                searchResult?.title ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (year.isNotEmpty)
                Text(year, style: Theme.of(context).textTheme.bodySmall),
              if (searchResult?.score != null)
                Text(
                  searchResult!.score!.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

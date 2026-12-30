import 'package:flutter/material.dart';

import '../details/calculator_utils.dart';
import '../home/models/search_result.dart';

class SearchResultCard extends StatelessWidget {
  const SearchResultCard({super.key, this.searchResult});

  final SearchResult? searchResult;

  @override
  Widget build(BuildContext context) {
    final path = searchResult?.imageLink;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (path != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: Image.network(
                CalculatorUtils.posterUrl(path),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            children: [
              Text(searchResult?.title ?? '',
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              if (searchResult?.score != null)
                Text('Score: ${searchResult!.score!.toStringAsFixed(1)}'),
            ],
          ),
        ),
      ],
    );
  }
}

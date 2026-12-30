import 'dart:io';

import 'package:tvbc_repository/tvbc_repository.dart';

void main() async {
  final repo = TvbcRepository();
  final results = await repo.searchTVShows('lost');
  for (final show in results.results ?? []) {
    print(show.title);
  }
  exit(0);
}

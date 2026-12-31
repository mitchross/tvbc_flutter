import 'package:equatable/equatable.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

class SearchResult extends Equatable {
  const SearchResult({
    this.imageLink,
    this.backdropPath,
    this.firstAirDate,
    this.title,
    this.score,
    this.id,
    this.searchType = SearchType.tv,
  });

  final String? imageLink;
  final String? backdropPath;
  final String? firstAirDate;
  final String? title;
  final double? score;
  final String? id;
  final SearchType searchType;

  @override
  List<Object?> get props => [imageLink, backdropPath, firstAirDate, title, score, id, searchType];
}

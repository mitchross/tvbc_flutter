import 'package:equatable/equatable.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

class SearchResult extends Equatable {
  const SearchResult({
    this.imageLink,
    this.title,
    this.score,
    this.id,
    this.searchType = SearchType.tv,
  });

  final String? imageLink;
  final String? title;
  final double? score;
  final String? id;
  final SearchType searchType;

  @override
  List<Object?> get props => [imageLink, title, score, id, searchType];
}

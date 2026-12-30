import '../search_type.dart';
import '../themoviedb_api/models/models.dart';
import '../themoviedb_api/tmdb_apt_client.dart';

class SearchException implements Exception {}

class TvbcRepository {
  TvbcRepository() : _tmdbApiClient = TmdbApiClient();

  final TmdbApiClient _tmdbApiClient;

  Future<TvSearchResults> searchTVShows(String searchTerm) async {
    final r = await _tmdbApiClient.getTvSearchResultByTerm(searchTerm);
    if (r.results == null) throw SearchException();
    return r;
  }

  Future<MovieSearchResults> searchMovies(String searchTerm) =>
      _tmdbApiClient.getMovieSearchResultByTerm(searchTerm);

  Future<TvShowDetails?> getShowById(String id) => _tmdbApiClient.getTvShowById(id);

  Future<MovieDetails?> getMovieById(String id) =>
      _tmdbApiClient.getMovieById(id);

  Future<CastResponse?> getCast(String id, SearchType type) =>
      _tmdbApiClient.getCast(id, type.path);

  Future<JustWatchResponse?> getStreamingSources(String title) =>
      _tmdbApiClient.getStreamingSources(title);
}

import '../search_type.dart';
import '../themoviedb_api/models/models.dart';
import '../themoviedb_api/tmdb_apt_client.dart';

class SearchException implements Exception {}

class TvbcRepository {
  TvbcRepository({TmdbApiClient? tmdbApiClient})
      : _tmdbApiClient = tmdbApiClient ?? TmdbApiClient();

  final TmdbApiClient _tmdbApiClient;
  final Map<String, SeasonDetails> _seasonCache = {};

  Future<TvSearchResults> searchTVShows(String searchTerm, {int page = 1}) =>
      _tmdbApiClient.searchTv(searchTerm, page: page);

  Future<MovieSearchResults> searchMovies(String searchTerm, {int page = 1}) =>
      _tmdbApiClient.searchMovie(searchTerm, page: page);

  Future<TvShowDetails> getShowById(String id) =>
      _tmdbApiClient.getTvShowById(id);

  Future<MovieDetails> getMovieById(String id) =>
      _tmdbApiClient.getMovieById(id);

  Future<CastResponse> getCast(String id, SearchType type) =>
      _tmdbApiClient.getCast(id, type.path);

  Future<SeasonDetails> getSeasonDetails(String id, int seasonNumber) async {
    final key = '$id:$seasonNumber';
    final cached = _seasonCache[key];
    if (cached != null) return cached;
    final details = await _tmdbApiClient.getSeasonDetails(id, seasonNumber);
    _seasonCache[key] = details;
    return details;
  }

  Future<WatchProviders> getWatchProviders(String id, SearchType type) =>
      _tmdbApiClient.getWatchProviders(id, type.path);
}

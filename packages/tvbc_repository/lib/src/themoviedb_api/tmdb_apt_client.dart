import 'package:dio/dio.dart';

import 'models/models.dart';

/// TMDB client — parity with Kotlin `TheMovieDBService` + `JustWatchAPIService`.
class TmdbApiClient {
  static const String base = 'https://api.themoviedb.org/3';
  static const String apiKey = 'c94d67d2be21c404bce0cc3d7abd182d';

  final Dio _dio = Dio(BaseOptions(baseUrl: base));

  Map<String, dynamic> _auth() => {'api_key': apiKey, 'language': 'en-US'};

  Future<TvSearchResults> getTvSearchResultByTerm(String term) async {
    try {
      final r = await _dio.get('/search/tv', queryParameters: {
        ..._auth(),
        'page': 1,
        'query': term,
        'include_adult': false,
      });
      return TvSearchResults.fromJson(r.data as Map<String, dynamic>);
    } catch (_) {
      return const TvSearchResults();
    }
  }

  Future<MovieSearchResults> getMovieSearchResultByTerm(String term) async {
    try {
      final r = await _dio.get('/search/movie', queryParameters: {
        ..._auth(),
        'page': 1,
        'query': term,
        'include_adult': false,
      });
      return MovieSearchResults.fromJson(r.data as Map<String, dynamic>);
    } catch (_) {
      return const MovieSearchResults();
    }
  }

  Future<TvShowDetails?> getTvShowById(String id) async {
    try {
      final r = await _dio.get('/tv/$id', queryParameters: _auth());
      return TvShowDetails.fromJson(r.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<MovieDetails?> getMovieById(String id) async {
    try {
      final r = await _dio.get('/movie/$id', queryParameters: _auth());
      return MovieDetails.fromJson(r.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<CastResponse?> getCast(String id, String type) async {
    try {
      final r = await _dio.get('/$type/$id/credits',
          queryParameters: _auth());
      return CastResponse.fromJson(r.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<JustWatchResponse?> getStreamingSources(String title) async {
    try {
      final r = await Dio().post(
        'https://apis.justwatch.com/content/titles/en_US/popular',
        data: {'query': title},
        options: Options(headers: {
          'Content-Type': 'application/json',
          'User-Agent':
              'JustWatch Python client (github.com/dawoudt/JustWatchAPI)',
        }),
      );
      return JustWatchResponse.fromJson(r.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

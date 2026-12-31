import 'package:dio/dio.dart';

import 'models/models.dart';

class TmdbException implements Exception {
  TmdbException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => 'TmdbException($statusCode): $message';
}

/// TMDB client. API key is supplied via `--dart-define=TMDB_API_KEY=...`
/// (see README.md). No key is hard-coded in tracked source.
class TmdbApiClient {
  TmdbApiClient({String? apiKey, Dio? dio})
      : _apiKey = apiKey ?? const String.fromEnvironment('TMDB_API_KEY'),
        _dio = dio ?? Dio(BaseOptions(baseUrl: base));

  static const String base = 'https://api.themoviedb.org/3';
  final String _apiKey;
  final Dio _dio;

  Map<String, dynamic> _auth() => {'api_key': _apiKey, 'language': 'en-US'};

  Future<TvSearchResults> searchTv(String term, {int page = 1}) async {
    if (_apiKey.isEmpty) throw TmdbException('TMDB_API_KEY is not set');
    try {
      final r = await _dio.get('/search/tv', queryParameters: {
        ..._auth(),
        'page': page,
        'query': term,
        'include_adult': false,
      });
      return TvSearchResults.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw TmdbException(e.message ?? 'TMDB search failed',
          statusCode: e.response?.statusCode);
    }
  }

  Future<MovieSearchResults> searchMovie(String term, {int page = 1}) async {
    if (_apiKey.isEmpty) throw TmdbException('TMDB_API_KEY is not set');
    try {
      final r = await _dio.get('/search/movie', queryParameters: {
        ..._auth(),
        'page': page,
        'query': term,
        'include_adult': false,
      });
      return MovieSearchResults.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw TmdbException(e.message ?? 'TMDB search failed',
          statusCode: e.response?.statusCode);
    }
  }

  Future<TvShowDetails> getTvShowById(String id) async {
    if (_apiKey.isEmpty) throw TmdbException('TMDB_API_KEY is not set');
    try {
      final r = await _dio.get('/tv/$id', queryParameters: _auth());
      return TvShowDetails.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw TmdbException(e.message ?? 'TMDB tv details failed',
          statusCode: e.response?.statusCode);
    }
  }

  Future<MovieDetails> getMovieById(String id) async {
    if (_apiKey.isEmpty) throw TmdbException('TMDB_API_KEY is not set');
    try {
      final r = await _dio.get('/movie/$id', queryParameters: _auth());
      return MovieDetails.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw TmdbException(e.message ?? 'TMDB movie details failed',
          statusCode: e.response?.statusCode);
    }
  }

  Future<CastResponse> getCast(String id, String type) async {
    if (_apiKey.isEmpty) throw TmdbException('TMDB_API_KEY is not set');
    try {
      final r = await _dio.get('/$type/$id/credits', queryParameters: _auth());
      return CastResponse.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw TmdbException(e.message ?? 'TMDB cast failed',
          statusCode: e.response?.statusCode);
    }
  }

  Future<SeasonDetails> getSeasonDetails(String id, int seasonNumber) async {
    if (_apiKey.isEmpty) throw TmdbException('TMDB_API_KEY is not set');
    try {
      final r = await _dio.get('/tv/$id/season/$seasonNumber',
          queryParameters: _auth());
      return SeasonDetails.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw TmdbException(e.message ?? 'TMDB season failed',
          statusCode: e.response?.statusCode);
    }
  }

  Future<WatchProviders> getWatchProviders(String id, String type) async {
    if (_apiKey.isEmpty) throw TmdbException('TMDB_API_KEY is not set');
    try {
      final r = await _dio.get('/$type/$id/watch/providers',
          queryParameters: _auth());
      return WatchProviders.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw TmdbException(e.message ?? 'TMDB watch providers failed',
          statusCode: e.response?.statusCode);
    }
  }
}

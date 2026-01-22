import '../core/network/network_client.dart';
import '../core/exceptions/app_exception.dart';
import '../models/movie_detail.dart';
import '../models/upcoming_movies_response.dart';
import '../models/movie_videos_response.dart';
import '../models/search_movies_response.dart';
import 'interfaces/i_movie_service.dart';

class MovieService implements IMovieService {
  final INetworkClient _networkClient;

  MovieService(this._networkClient);

  @override
  Future<UpcomingMoviesResponse> getUpcomingMovies({
    int page = 1,
    String language = 'en-US',
  }) async {
    try {
      final response = await _networkClient.get(
        '/movie/upcoming',
        queryParameters: {
          'language': language,
          'page': page.toString(),
        },
      );

      return UpcomingMoviesResponse.fromJson(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch upcoming movies: ${e.toString()}');
    }
  }

  @override
  Future<MovieDetail> getMovieDetails({
    required int movieId,
    String language = 'en-US',
  }) async {
    try {
      final response = await _networkClient.get(
        '/movie/$movieId',
        queryParameters: {
          'language': language,
        },
      );

      return MovieDetail.fromJson(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch movie details: ${e.toString()}');
    }
  }

  @override
  Future<MovieVideosResponse> getMovieVideos({
    required int movieId,
    String language = 'en-US',
  }) async {
    try {
      final response = await _networkClient.get(
        '/movie/$movieId/videos',
        queryParameters: {
          'language': language,
        },
      );

      return MovieVideosResponse.fromJson(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch movie videos: ${e.toString()}');
    }
  }

  @override
  Future<SearchMoviesResponse> searchMovies({
    required String query,
    int page = 1,
    String language = 'en-US',
  }) async {
    try {
      final response = await _networkClient.get(
        '/search/movie',
        queryParameters: {
          'query': query,
          'language': language,
          'page': page.toString(),
        },
      );

      return SearchMoviesResponse.fromJson(response);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to search movies: ${e.toString()}');
    }
  }
}

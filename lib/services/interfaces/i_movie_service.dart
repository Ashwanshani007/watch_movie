import '../../models/movie_detail.dart';
import '../../models/upcoming_movies_response.dart';
import '../../models/movie_videos_response.dart';
import '../../models/search_movies_response.dart';

abstract class IMovieService {
  Future<UpcomingMoviesResponse> getUpcomingMovies({
    int page = 1,
    String language = 'en-US',
  });

  Future<MovieDetail> getMovieDetails({
    required int movieId,
    String language = 'en-US',
  });

  Future<MovieVideosResponse> getMovieVideos({
    required int movieId,
    String language = 'en-US',
  });

  Future<SearchMoviesResponse> searchMovies({
    required String query,
    int page = 1,
    String language = 'en-US',
  });
}

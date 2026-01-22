class ApiConstants {
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w780';
  static const String posterBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String backdropBaseUrl = 'https://image.tmdb.org/t/p/w1280';
  
  static const String apiKey = 'dbdd665bb697cd68ae5178726c78e006';
  static const String bearerToken = 'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJkYmRkNjY1YmI2OTdjZDY4YWU1MTc4NzI2Yzc4ZTAwNiIsIm5iZiI6MTc2OTAxMzIyNy45NDUsInN1YiI6IjY5NzBmZmViNmM3NThjZTM5Nzg1ODFhZCIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.Mth-39fyDUIXXOFvOsRjY1JBTGHRYZcWJYR9qJLIoK0';
  
  static const String upcomingMoviesEndpoint = '/movie/upcoming';
  static const String movieDetailsEndpoint = '/movie';
  static const String movieVideosEndpoint = '/movie/{id}/videos';
  static const String searchMoviesEndpoint = '/search/movie';
  
  static const String youtubeBaseUrl = 'https://www.youtube.com/watch?v=';
  static const String youtubeEmbedBaseUrl = 'https://www.youtube.com/embed/';
  
  static const String appName = 'Watch Movie';
  static const String errorMessage = 'Something went wrong. Please try again.';
  static const String noInternetMessage = 'No internet connection. Please check your network.';
}

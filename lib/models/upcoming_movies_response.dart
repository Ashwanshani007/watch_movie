import 'movie.dart';

class UpcomingMoviesResponse {
  final String maximum;
  final String minimum;
  final int page;
  final List<Movie> results;
  final int totalPages;
  final int totalResults;

  UpcomingMoviesResponse({
    required this.maximum,
    required this.minimum,
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory UpcomingMoviesResponse.fromJson(Map<String, dynamic> json) {
    return UpcomingMoviesResponse(
      maximum: json['dates']?['maximum'] as String? ?? '',
      minimum: json['dates']?['minimum'] as String? ?? '',
      page: json['page'] as int? ?? 1,
      results: (json['results'] as List<dynamic>?)
              ?.map((e) => Movie.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalPages: json['total_pages'] as int? ?? 0,
      totalResults: json['total_results'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dates': {
        'maximum': maximum,
        'minimum': minimum,
      },
      'page': page,
      'results': results.map((e) => e.toJson()).toList(),
      'total_pages': totalPages,
      'total_results': totalResults,
    };
  }
}

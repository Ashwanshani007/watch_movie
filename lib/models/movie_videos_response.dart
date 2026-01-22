import 'video.dart';

class MovieVideosResponse {
  final int id;
  final List<Video> results;

  MovieVideosResponse({
    required this.id,
    required this.results,
  });

  factory MovieVideosResponse.fromJson(Map<String, dynamic> json) {
    return MovieVideosResponse(
      id: json['id'] as int? ?? 0,
      results: (json['results'] as List<dynamic>?)
              ?.map((e) => Video.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'results': results.map((e) => e.toJson()).toList(),
    };
  }

  Video? get officialTrailer {
    if (results.isEmpty) return null;
    
    try {
      final officialTrailer = results.firstWhere(
        (video) => video.isTrailer && video.official,
      );
      return officialTrailer;
    } catch (e) {
      try {
        final trailer = results.firstWhere(
          (video) => video.isTrailer,
        );
        return trailer;
      } catch (e) {
        return results.first;
      }
    }
  }
}

import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/static_movie.dart';

class StaticMovieService {
  static Future<List<StaticMovie>> loadStaticMovies() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/data/static_movies.json');
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => StaticMovie.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }
}

import 'package:stacked/stacked.dart';
import '../models/movie.dart';
import '../services/interfaces/i_movie_service.dart';
import '../core/di/service_locator.dart';
import '../core/exceptions/app_exception.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MovieListViewModel extends BaseViewModel {
  final IMovieService _movieService = locator<IMovieService>();

  final List<Movie> _movies = [];
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String? _errorMessage;

  List<Movie> get movies => _movies;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;

  Future<void> loadUpcomingMovies({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _movies.clear();
      _hasMore = true;
      _errorMessage = null;
    }

    if (!_hasMore || isBusy) return;

    try {
      setBusy(true);
      _errorMessage = null;

      final response = await _movieService.getUpcomingMovies(
        page: _currentPage,
      );

      _movies.addAll(response.results);
      _totalPages = response.totalPages;
      _currentPage++;
      _hasMore = _currentPage <= _totalPages;

      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      Fluttertoast.showToast(
        msg: e.message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load movies';
      Fluttertoast.showToast(
        msg: 'Failed to load movies',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      notifyListeners();
    } finally {
      setBusy(false);
    }
  }

  Future<void> refreshMovies() async {
    await loadUpcomingMovies(refresh: true);
  }
}

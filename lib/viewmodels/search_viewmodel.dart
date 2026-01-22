import 'package:stacked/stacked.dart';
import '../models/movie.dart';
import '../services/interfaces/i_movie_service.dart';
import '../core/di/service_locator.dart';
import '../core/exceptions/app_exception.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SearchViewModel extends BaseViewModel {
  final IMovieService _movieService = locator<IMovieService>();

  final List<Movie> _searchResults = [];
  String _searchQuery = '';
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  String? _errorMessage;
  bool _isSearching = false;

  List<Movie> get searchResults => _searchResults;
  String get searchQuery => _searchQuery;
  bool get hasMore => _hasMore;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;
  bool get hasResults => _searchResults.isNotEmpty;
  bool get hasNoResults => !_isSearching && _searchQuery.isNotEmpty && _searchResults.isEmpty;

  Future<void> searchMovies(String query, {bool loadMore = false}) async {
    if (query.trim().isEmpty) {
      _searchResults.clear();
      _searchQuery = '';
      _hasMore = true;
      _currentPage = 1;
      notifyListeners();
      return;
    }

    if (loadMore) {
      if (!_hasMore || isBusy) return;
    } else {
      _currentPage = 1;
      _searchResults.clear();
      _hasMore = true;
      _searchQuery = query;
    }

    try {
      setBusy(true);
      _isSearching = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _movieService.searchMovies(
        query: _searchQuery,
        page: _currentPage,
      );

      _searchResults.addAll(response.results);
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
      _errorMessage = 'Failed to search movies';
      Fluttertoast.showToast(
        msg: 'Failed to search movies',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      notifyListeners();
    } finally {
      setBusy(false);
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults.clear();
    _searchQuery = '';
    _currentPage = 1;
    _hasMore = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadMoreResults() async {
    if (_searchQuery.isNotEmpty) {
      await searchMovies(_searchQuery, loadMore: true);
    }
  }
}

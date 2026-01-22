import 'dart:async';
import 'package:stacked/stacked.dart';
import '../models/static_movie.dart';
import '../services/static_movie_service.dart';
import 'search_viewmodel.dart';

class WatchScreenViewModel extends BaseViewModel {
  bool _isSearchMode = false;
  bool _showSearchResults = false;
  final List<StaticMovie> _staticMovies = [];
  bool _isLoadingStatic = true;
  Timer? _debounceTimer;
  SearchViewModel? _searchViewModel;
  String _searchText = '';

  bool get isSearchMode => _isSearchMode;
  bool get showSearchResults => _showSearchResults;
  List<StaticMovie> get staticMovies => _staticMovies;
  bool get isLoadingStatic => _isLoadingStatic;
  String get searchText => _searchText;

  int get searchResultsCount => _searchViewModel?.searchResults.length ?? 0;

  SearchViewModel getSearchViewModel() {
    _searchViewModel ??= SearchViewModel();
    return _searchViewModel!;
  }

  WatchScreenViewModel() {
    _loadStaticMovies();
  }

  Future<void> _loadStaticMovies() async {
    try {
      _isLoadingStatic = true;
      notifyListeners();

      final movies = await StaticMovieService.loadStaticMovies();
      _staticMovies.clear();
      _staticMovies.addAll(movies);
      _isLoadingStatic = false;
      notifyListeners();
    } catch (e) {
      _isLoadingStatic = false;
      notifyListeners();
    }
  }

  void toggleSearchMode() {
    _isSearchMode = !_isSearchMode;
    _showSearchResults = false;
    if (!_isSearchMode) {
      _searchText = '';
      _searchViewModel?.clearSearch();
    }
    notifyListeners();
  }

  void hideSearchField() {
    _showSearchResults = true;
    notifyListeners();
  }

  void showSearchField() {
    _showSearchResults = false;
    notifyListeners();
  }

  void onSearchChanged(String value, SearchViewModel searchViewModel) {
    _searchText = value;
    notifyListeners();

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (value.trim().isNotEmpty) {
        searchViewModel.searchMovies(value.trim());
      } else {
        searchViewModel.clearSearch();
      }
    });
  }

  void clearSearch() {
    _searchText = '';
    _searchViewModel?.clearSearch();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

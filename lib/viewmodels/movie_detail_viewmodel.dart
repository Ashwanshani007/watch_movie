import 'package:stacked/stacked.dart';
import '../models/movie_detail.dart';
import '../models/video.dart';
import '../services/interfaces/i_movie_service.dart';
import '../core/di/service_locator.dart';
import '../core/exceptions/app_exception.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MovieDetailViewModel extends BaseViewModel {
  final IMovieService _movieService = locator<IMovieService>();

  MovieDetail? _movieDetail;
  Video? _trailerVideo;
  bool _isLoadingDetail = false;
  bool _isLoadingVideos = false;
  String? _errorMessage;

  MovieDetail? get movieDetail => _movieDetail;
  Video? get trailerVideo => _trailerVideo;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isLoadingVideos => _isLoadingVideos;
  String? get errorMessage => _errorMessage;
  bool get hasTrailer => _trailerVideo != null;

  Future<void> loadMovieDetails(int movieId) async {
    try {
      _isLoadingDetail = true;
      _errorMessage = null;
      notifyListeners();

      _movieDetail = await _movieService.getMovieDetails(movieId: movieId);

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
      _errorMessage = 'Failed to load movie details';
      Fluttertoast.showToast(
        msg: 'Failed to load movie details',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      notifyListeners();
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> loadMovieVideos(int movieId) async {
    try {
      _isLoadingVideos = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _movieService.getMovieVideos(movieId: movieId);
      _trailerVideo = response.officialTrailer;

      if (_trailerVideo == null) {
        Fluttertoast.showToast(
          msg: 'No trailer available for this movie',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }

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
      _errorMessage = 'Failed to load movie videos';
      Fluttertoast.showToast(
        msg: 'Failed to load movie videos',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      notifyListeners();
    } finally {
      _isLoadingVideos = false;
      notifyListeners();
    }
  }

  Future<void> initialize(int movieId) async {
    await Future.wait([
      loadMovieDetails(movieId),
      loadMovieVideos(movieId),
    ]);
  }
}

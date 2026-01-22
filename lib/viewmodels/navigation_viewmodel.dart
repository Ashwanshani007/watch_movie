import 'package:stacked/stacked.dart';

class NavigationViewModel extends BaseViewModel {
  int _currentIndex = 1; // Start with Watch screen

  int get currentIndex => _currentIndex;

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }
}

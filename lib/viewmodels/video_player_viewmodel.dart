import 'package:stacked/stacked.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoPlayerViewModel extends BaseViewModel {
  YoutubePlayerController? _controller;
  bool _hasError = false;

  YoutubePlayerController? get controller => _controller;
  @override
  bool get hasError => _hasError;

  void initializePlayer(String videoKey) {
    try {
      _controller = YoutubePlayerController(
        initialVideoId: videoKey,
        flags: const YoutubePlayerFlags(
          autoPlay: true,
          mute: false,
          enableCaption: true,
        ),
      )..addListener(_listener);
      notifyListeners();
    } catch (e) {
      _hasError = true;
      notifyListeners();
    }
  }

  void _listener() {
    if (_controller?.value.isReady ?? false) {
      final position = _controller!.value.position;
      final duration = _controller!.metadata.duration;

      if (duration.inSeconds > 0 &&
          position.inSeconds >= duration.inSeconds - 1) {
        Future.delayed(const Duration(seconds: 1), () {
          if (_controller != null) {
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

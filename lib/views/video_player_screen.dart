import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stacked/stacked.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../viewmodels/video_player_viewmodel.dart';

class VideoPlayerScreen extends StatelessWidget {
  final String videoUrl;
  final String videoKey;

  const VideoPlayerScreen({
    super.key,
    required this.videoUrl,
    required this.videoKey,
  });

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<VideoPlayerViewModel>.reactive(
      viewModelBuilder: () {
        final viewModel = VideoPlayerViewModel();
        viewModel.initializePlayer(videoKey);
        return viewModel;
      },
      onViewModelReady: (viewModel) {
        viewModel.controller?.addListener(() {
          if (viewModel.controller?.value.isReady ?? false) {
            final position = viewModel.controller!.value.position;
            final duration = viewModel.controller!.metadata.duration;

            if (duration.inSeconds > 0 &&
                position.inSeconds >= duration.inSeconds - 1) {
              Future.delayed(const Duration(seconds: 1), () {
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              });
            }
          }
        });
      },
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: viewModel.hasError
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.white, size: 64),
                            const SizedBox(height: 16),
                            Text(
                              'Failed to load video',
                              style: GoogleFonts.poppins(color: Colors.white),
                            ),
                          ],
                        )
                      : viewModel.controller != null
                          ? YoutubePlayer(
                              controller: viewModel.controller!,
                              showVideoProgressIndicator: true,
                              progressIndicatorColor: Colors.red,
                              onReady: () {
                                viewModel.controller!.play();
                              },
                            )
                          : const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

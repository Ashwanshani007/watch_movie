import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stacked/stacked.dart';
import 'package:watch_movie/core/utils/extensions/date_extensions.dart';
import '../viewmodels/movie_detail_viewmodel.dart';
import '../widgets/app_image.dart';
import '../widgets/get_tickets_button.dart';
import '../widgets/watch_trailer_button.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import '../core/constants/api_constants.dart';
import '../core/theme/app_colors.dart';
import 'video_player_screen.dart';

class MovieDetailScreen extends StatelessWidget {
  final int movieId;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
  });

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MovieDetailViewModel>.reactive(
      viewModelBuilder: () => MovieDetailViewModel()..initialize(movieId),
      builder: (context, viewModel, child) {
        return Scaffold(
          body: _buildBody(context, viewModel),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MovieDetailViewModel viewModel) {
    if (viewModel.isLoadingDetail && viewModel.movieDetail == null) {
      return const Scaffold(
        body: LoadingWidget(message: 'Loading movie details...'),
      );
    }

    if (viewModel.errorMessage != null && viewModel.movieDetail == null) {
      return Scaffold(
        appBar: AppBar(),
        body: AppErrorWidget(
          message: viewModel.errorMessage!,
          onRetry: () => viewModel.initialize(movieId),
        ),
      );
    }

    final movie = viewModel.movieDetail;
    if (movie == null) {
      return const Scaffold(
        body: AppErrorWidget(message: 'Movie details not available'),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 450,
            pinned: true,
            backgroundColor: AppColors.headerColor,

            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  Positioned.fill(
                    child: AppImage(
                      imagePath: movie.backdropPath,
                      fullUrl: movie.backdropPath != null
                          ? '${ApiConstants.backdropBaseUrl}${movie.backdropPath}'
                          : null,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.3),
                            Colors.black.withValues(alpha: 0.7),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              centerTitle: true,
              title: SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      movie.title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        shadows: const [
                          Shadow(
                            offset: Offset(1, 1),
                            blurRadius: 3,
                            color: Colors.black87,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      textAlign: TextAlign.center,
                      "In theaters ${movie.releaseDate?.toReadableDate() ?? ""}",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    GetTicketsButton(
                      onPressed: () {
                       Fluttertoast.showToast(msg: "comming soon");
                      },
                    ),
                    const SizedBox(height: 8),
                    if (viewModel.hasTrailer)
                      WatchTrailerButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VideoPlayerScreen(
                                videoUrl: viewModel.trailerVideo!.youtubeUrl,
                                videoKey: viewModel.trailerVideo!.key,
                              ),
                            ),
                          );
                        },
                        isLoading: viewModel.isLoadingVideos,
                      )
                    else if (viewModel.isLoadingVideos)
                      const WatchTrailerButton(
                        isLoading: true,
                      )
                    else
                      const WatchTrailerButton(
                        onPressed: null,
                      ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0,horizontal: 35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Genres",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (movie.genres.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      children: movie.genres
                          .map((genre) => Container(
                                decoration: BoxDecoration(
                                  color: _getGenreColor(genre.name),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                margin: EdgeInsets.only(bottom: 8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  child: Text(
                                    genre.name,
                                    style: GoogleFonts.poppins(
                                      color: AppColors.whiteText,
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),

                  ],
                  const SizedBox(height: 16),

                  Container(
                    height: 1,
                    width: double.infinity,
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.2)),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Overview',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    movie.overview,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }



  Color _getGenreColor(String genreName) {

    final genreColorMap = {
      'Action': const Color(0xFF15D2BC),
      'Thriller': const Color(0xFFE26CA5),
      'Science': const Color(0xFF564CA3),
      'Fiction': const Color(0xFFCD9D0F),};
    final normalizedName = genreName.toLowerCase();
    for (var entry in genreColorMap.entries) {
      if (normalizedName.contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    final hash = genreName.hashCode;

    final random = (hash.abs() % 1000) / 1000.0;

    final hue = (random * 360) % 360;
    final saturation = 0.6 + (random * 0.4);
    final lightness = 0.4 + (random * 0.3);


    return HSLColor.fromAHSL(1.0, hue, saturation, lightness).toColor();
  }
}

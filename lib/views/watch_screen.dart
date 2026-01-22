import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stacked/stacked.dart';
import '../viewmodels/movie_list_viewmodel.dart';
import '../viewmodels/search_viewmodel.dart';
import '../viewmodels/watch_screen_viewmodel.dart';
import '../widgets/movie_poster_card.dart';
import '../widgets/searched_item.dart';
import '../widgets/static_movie_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import '../core/theme/app_colors.dart';
import 'movie_detail_screen.dart';

class WatchScreen extends StatelessWidget {
  const WatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<WatchScreenViewModel>.reactive(
      viewModelBuilder: () => WatchScreenViewModel(),
      builder: (context, watchViewModel, child) {
        return ViewModelBuilder<MovieListViewModel>.reactive(
          viewModelBuilder: () => MovieListViewModel()..loadUpcomingMovies(),
          builder: (context, movieListViewModel, child) {
            return ViewModelBuilder<SearchViewModel>.reactive(
              viewModelBuilder: () => watchViewModel.getSearchViewModel(),
              builder: (context, searchViewModel, child) {
                return Scaffold(
                  backgroundColor: AppColors.screenBackground,
                  appBar: watchViewModel.isSearchMode
                      ? (watchViewModel.showSearchResults
                          ? _buildResultsAppBar(context, watchViewModel)
                          : _buildSearchAppBar(context, watchViewModel, searchViewModel))
                      : _buildNormalAppBar(context, watchViewModel),
                  body: watchViewModel.isSearchMode
                      ? _buildSearchBody(context, watchViewModel, movieListViewModel, searchViewModel)
                      : _buildWatchBody(context, movieListViewModel),
                );
              },
            );
          },
        );
      },
    );
  }

  PreferredSizeWidget _buildNormalAppBar(
      BuildContext context, WatchScreenViewModel viewModel) {
    return AppBar(
      title: const Text('Watch'),
      centerTitle: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: viewModel.toggleSearchMode,
        ),
      ],
    );
  }

  PreferredSizeWidget _buildSearchAppBar(
      BuildContext context, WatchScreenViewModel watchViewModel, SearchViewModel searchViewModel) {
    if (watchViewModel.searchText.trim().isNotEmpty && searchViewModel.searchQuery != watchViewModel.searchText.trim()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        searchViewModel.searchMovies(watchViewModel.searchText.trim());
      });
    }
    
    return AppBar(
      automaticallyImplyLeading: false,
      title: Container(
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.searchBarBackground,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: AppColors.searchBarBorder,
            width: 1,
          ),
        ),
        child: TextField(
          controller: TextEditingController(text: watchViewModel.searchText)
            ..selection = TextSelection.collapsed(
                offset: watchViewModel.searchText.length),
          autofocus: true,
          style: GoogleFonts.poppins(color: AppColors.primaryText),
          decoration: InputDecoration(
            hintText: 'TV shows, movies and more',
            hintStyle: GoogleFonts.poppins(color: AppColors.secondaryText),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            prefixIcon: const Icon(Icons.search),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: const Icon(Icons.close,
                    color: AppColors.secondaryText, size: 30),
                onPressed: () {
                  watchViewModel.clearSearch();
                  watchViewModel.toggleSearchMode();
                },
              ),
            ),
          ),
          onChanged: (value) {
            watchViewModel.onSearchChanged(value, searchViewModel);
          },
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              watchViewModel.hideSearchField();
            }
          },
          textInputAction: TextInputAction.done,
        ),
      ),
    );
  }

  PreferredSizeWidget _buildResultsAppBar(
      BuildContext context, WatchScreenViewModel viewModel) {
    return AppBar(
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: AppColors.primaryText),
        onPressed: viewModel.showSearchField,
      ),
      title: Text(
        '${viewModel.searchResultsCount} Results Found',
        style: GoogleFonts.poppins(color: AppColors.primaryText, fontSize: 16),
      ),
      centerTitle: false,
    );
  }

  Widget _buildWatchBody(BuildContext context, MovieListViewModel viewModel) {
    if (viewModel.isBusy && viewModel.movies.isEmpty) {
      return const LoadingWidget(message: 'Loading movies...');
    }

    if (viewModel.errorMessage != null && viewModel.movies.isEmpty) {
      return AppErrorWidget(
        message: viewModel.errorMessage!,
        onRetry: () => viewModel.refreshMovies(),
      );
    }

    if (viewModel.movies.isEmpty) {
      return AppErrorWidget(
        message: 'No movies found',
        onRetry: () => viewModel.refreshMovies(),
      );
    }

    return RefreshIndicator(
      onRefresh: () => viewModel.refreshMovies(),
      child: Container(
        padding: EdgeInsets.only(top: 12),
        decoration: BoxDecoration(
            color: AppColors.searchBarBackground,
            border: Border(top: BorderSide(color: Colors.black.withValues(alpha: 0.11)))
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: viewModel.movies.length + (viewModel.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == viewModel.movies.length) {
              if (viewModel.hasMore && !viewModel.isBusy) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  viewModel.loadUpcomingMovies();
                });
              }
              return viewModel.isBusy
                  ? const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : const SizedBox.shrink();
            }

            final movie = viewModel.movies[index];
            return MoviePosterCard(
              movie: movie,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MovieDetailScreen(movieId: movie.id),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchBody(BuildContext context, WatchScreenViewModel watchViewModel,
      MovieListViewModel movieListViewModel, SearchViewModel searchViewModel) {
    final searchQuery = watchViewModel.searchText.trim();

    if (searchQuery.isEmpty) {
      if (watchViewModel.isLoadingStatic) {
        return const LoadingWidget(message: 'Loading...');
      }

      if (watchViewModel.staticMovies.isEmpty) {
        return Center(
          child: Text(
            'No static movies available',
            style: GoogleFonts.poppins(color: AppColors.secondaryText),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.only(top: 18.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.searchBarBackground,
            border: Border(top: BorderSide(color: Colors.black.withValues(alpha: 0.11)))
          ),
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: watchViewModel.staticMovies.length,
            itemBuilder: (context, index) {
              final staticMovie = watchViewModel.staticMovies[index];
              return StaticMovieCard(
                name: staticMovie.name,
                imagePath: staticMovie.image,
              );
            },
          ),
        ),
      );
    }

    if (watchViewModel.showSearchResults &&
        searchViewModel.searchResults.isEmpty &&
        !searchViewModel.isSearching) {
      return Center(
        child: Text(
          'Start typing to search movies...',
          style: GoogleFonts.poppins(color: AppColors.secondaryText),
        ),
      );
    }

    if (searchViewModel.isSearching && searchViewModel.searchResults.isEmpty) {
      return const LoadingWidget(message: 'Searching...');
    }

    if (searchViewModel.hasNoResults) {
      return AppErrorWidget(
        message: 'No movies found for "$searchQuery"',
        icon: Icons.search_off,
      );
    }

    if (searchViewModel.errorMessage != null &&
        searchViewModel.searchResults.isEmpty) {
      return AppErrorWidget(
        message: searchViewModel.errorMessage!,
        onRetry: () => searchViewModel.searchMovies(searchQuery),
      );
    }

    if (searchViewModel.searchResults.isEmpty) {
      return Center(
        child: Text(
          'Start typing to search movies...',
          style: GoogleFonts.poppins(color: AppColors.secondaryText),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount:
          searchViewModel.searchResults.length + (searchViewModel.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == searchViewModel.searchResults.length) {
          if (searchViewModel.hasMore && !searchViewModel.isSearching) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              searchViewModel.loadMoreResults();
            });
          }
          return searchViewModel.isSearching
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                )
              : const SizedBox.shrink();
        }

        final movie = searchViewModel.searchResults[index];
        return MoviePosterCardSearched(
          movie: movie,
          index: index,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MovieDetailScreen(movieId: movie.id),
              ),
            );
          },
        );
      },
    );
  }
}

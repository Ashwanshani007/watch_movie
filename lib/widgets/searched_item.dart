import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_constants.dart';
import '../models/movie.dart';
import 'app_image.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/api_constants.dart';

class MoviePosterCardSearched extends StatelessWidget {
  final Movie movie;
  final int index;
  final VoidCallback? onTap;

  const MoviePosterCardSearched({
    super.key,
    required this.movie,
    required this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Visibility(
            visible: index==0,
            child: Column(
              children: [
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text("Top results",style: GoogleFonts.poppins(color: AppColors.primaryText),textAlign: TextAlign.start,),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  height: 1,
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.2)),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(color: AppColors.searchBarBackground),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 100,
                          width: 130,
                          child: AppImage(
                            imagePath: movie.posterPath,
                            fullUrl: movie.posterPath != null
                                ? '${ApiConstants.posterBaseUrl}${movie.posterPath}'
                                : null,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      SizedBox(width: 21,),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: AppColors.primaryText,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            "Genre Here",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8,)
                    ],
                  ),
                ),
                SvgPicture.asset(
                  '${AppConstants.basePathIcons}option.svg',
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

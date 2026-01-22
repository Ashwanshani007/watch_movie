import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stacked/stacked.dart';
import '../core/theme/app_colors.dart';
import '../viewmodels/navigation_viewmodel.dart';
import 'dashboard_screen.dart';
import 'watch_screen.dart';
import 'media_library_screen.dart';
import 'more_screen.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<NavigationViewModel>.reactive(
      viewModelBuilder: () => NavigationViewModel(),
      builder: (context, viewModel, child) {
        final screens = const [
          DashboardScreen(),
          WatchScreen(),
          MediaLibraryScreen(),
          MoreScreen(),
        ];

        return Scaffold(
          body: screens[viewModel.currentIndex],
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.bottomBarColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(27),
                topRight: Radius.circular(27),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(27.0),
                topRight: Radius.circular(27.0),
              ),
              child: BottomNavigationBar(
                currentIndex: viewModel.currentIndex,
                onTap: viewModel.setCurrentIndex,
                type: BottomNavigationBarType.fixed,
                backgroundColor: AppColors.bottomBarColor,
                selectedItemColor: AppColors.selectedColor,
                unselectedItemColor: AppColors.unselectedColor,
                selectedLabelStyle: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard_outlined),
                    activeIcon: Icon(Icons.dashboard),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.play_circle_outline),
                    activeIcon: Icon(Icons.play_circle),
                    label: 'Watch',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.video_library_outlined),
                    activeIcon: Icon(Icons.video_library),
                    label: 'Media Library',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.more_horiz),
                    activeIcon: Icon(Icons.more_horiz),
                    label: 'More',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

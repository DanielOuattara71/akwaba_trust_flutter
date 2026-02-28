import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/home_widgets.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home_screen.dart';
import 'placeholder_screens.dart';
import 'favorites_screen.dart';

// ─────────────────────────────────────────────
// MainShell - Root scaffold with bottom nav
// ─────────────────────────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ExploreScreen(),
    const FavoritesScreen(), // center FAB - AI screen placeholder
    // Favorites screen
    const ProfileScreen(),
  ];

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  String get _screenTitle {
    switch (_currentIndex) {
      case 1:
        return 'Explore';
      case 2:
        return 'Favoris';
    
      case 3:
        return 'Profile';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBodyBehindAppBar: false,
        appBar: _currentIndex == 0
            ? const AkwabaAppBar()
            : AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                title: Text(_screenTitle,
                    style: AppTextStyles.appBarTitle
                        .copyWith(fontSize: 18)),
              ),
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: AkwabaBottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onNavTap,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../backend/providers/app_providers.dart';
import '../core_ui/widgets/app_background.dart';
import '../core_ui/widgets/custom_bottom_nav.dart';
import 'home/home_screen.dart';
import 'randomizer/randomizer_screen.dart';
import 'add_recipe/add_recipe_screen.dart';
import 'profile/profile_screen.dart';
import 'board/board_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      ref.read(driveBackupServiceProvider).backupData();
    }
  }

  List<Widget> _buildPages(BuildContext context) => [
    const HomeScreen(),
    const RandomizerScreen(),
    const BoardScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        isActive: true, 
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.0, 0.03), // Hiệu ứng bay gối nhẹ nhàng từ dưới lên (3%)
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey<int>(_currentIndex),
                  child: pages[_currentIndex],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CustomBottomNav(
                currentIndex: _currentIndex,
                onTabSelected: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                onAddPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AddRecipeScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

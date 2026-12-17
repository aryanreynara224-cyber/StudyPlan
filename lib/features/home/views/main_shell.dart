import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/garden_music_service.dart';
import '../../../shared/widgets/level_up_dialog.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';
import '../../garden/viewmodels/garden_viewmodel.dart';
import '../../garden/views/garden_screen.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';
import '../../profile/views/profile_screen.dart';
import '../../schedule/views/schedule_screen.dart';
import '../../tasks/views/tasks_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.uid});

  final String uid;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  static const int _gardenTabIndex = 3;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GardenMusicService.instance.pause();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<GardenViewModel>().simulateNow();
      context.read<DailyQuestViewModel>().ensureTodayQuests();
      // Lanjutkan musik kebun hanya jika tab Garden sedang dibuka.
      if (_currentIndex == _gardenTabIndex) {
        GardenMusicService.instance.start();
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      GardenMusicService.instance.pause();
    }
  }

  void _navigateTab(int idx) {
    setState(() => _currentIndex = idx);
    if (idx == _gardenTabIndex) {
      context.read<GardenViewModel>().simulateNow();
      GardenMusicService.instance.start();
    } else {
      GardenMusicService.instance.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileVm = context.watch<ProfileViewModel>();
    final levelUp = profileVm.pendingLevelUp;
    if (levelUp != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        profileVm.consumeLevelUpEvent();
        showDialog<void>(
          context: context,
          builder: (_) => LevelUpDialog(
            newLevel: levelUp.newLevel,
            unlockedPlots: levelUp.unlockedPlots,
          ),
        );
      });
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onNavigateTab: _navigateTab),
          const ScheduleScreen(),
          const TasksScreen(),
          const GardenScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _navigateTab,
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
        indicatorColor: isDark
            ? AppColors.darkAccentNeon.withValues(alpha: 0.22)
            : AppColors.lightGreen,
        destinations: const [
          NavigationDestination(
            icon: Icon(LucideIcons.home),
            selectedIcon: Icon(LucideIcons.home, color: AppColors.primaryGreen),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.calendarClock),
            selectedIcon: Icon(
              LucideIcons.calendarClock,
              color: AppColors.primaryGreen,
            ),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.checkSquare),
            selectedIcon: Icon(
              LucideIcons.checkSquare,
              color: AppColors.primaryGreen,
            ),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.sprout),
            selectedIcon: Icon(
              LucideIcons.sprout,
              color: AppColors.primaryGreen,
            ),
            label: 'Garden',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.user),
            selectedIcon: Icon(LucideIcons.user, color: AppColors.primaryGreen),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

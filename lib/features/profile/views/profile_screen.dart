import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/studyplan_avatar.dart';
import '../../authentication/viewmodels/auth_viewmodel.dart';
import '../../calendar/views/calendar_screen.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';
import '../../daily_quests/views/daily_quests_screen.dart';
import '../../garden/viewmodels/garden_viewmodel.dart';
import '../../inventory/views/inventory_screen.dart';
import '../../notes/views/notes_screen.dart';
import '../../study_goals/viewmodels/study_goals_viewmodel.dart';
import '../../study_goals/views/study_goals_screen.dart';
import '../../tasks/viewmodels/tasks_viewmodel.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/achievement_grid.dart';
import '../widgets/grade_tracker_style_stats.dart';
import '../widgets/profile_photo_picker_sheet.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _changeProfilePhoto(
    BuildContext context,
    ProfileViewModel profileVm,
  ) async {
    final profile = profileVm.profile;
    if (profile == null) return;

    final selection = await showProfilePhotoPickerSheet(
      context,
      name: profile.fullName,
      currentPhotoUrl: profile.photoUrl,
    );
    if (selection == null || !context.mounted) return;

    await profileVm.updateProfilePhoto(
      selection.cleared ? null : selection.photoUrl,
    );
    if (profileVm.profile != null && context.mounted) {
      context.read<AuthViewModel>().updateCachedProfile(profileVm.profile!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            selection.cleared
                ? 'Foto profil dihapus.'
                : 'Foto profil berhasil diperbarui!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileVm = context.watch<ProfileViewModel>();
    final tasksVm = context.watch<TasksViewModel>();
    final goalsVm = context.watch<StudyGoalsViewModel>();
    final gardenVm = context.watch<GardenViewModel>();
    final questVm = context.watch<DailyQuestViewModel>();

    final profile = profileVm.profile;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final totalTasks = tasksVm.allTasks.length;
    final completedTasks = tasksVm.completedTasks.length;
    final taskRate = totalTasks > 0 ? completedTasks / totalTasks : 0.0;

    final goalRate = goalsVm.goals.isNotEmpty
        ? goalsVm.goals.fold<double>(0.0, (s, g) => s + g.progressRatio) /
            goalsVm.goals.length
        : (goalsVm.totalMinutesLogged > 0 ? 0.5 : 0.0);

    final activePlants = gardenVm.activePlants;
    final gardenRate = activePlants.isNotEmpty
        ? activePlants.fold<double>(0.0, (s, p) => s + p.growthProgress) /
            activePlants.length
        : (profile.harvestedCount > 0 ? 1.0 : 0.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Statistik'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
            icon: const Icon(LucideIcons.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        children: [
          // User Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  StudyPlanAvatar(
                    name: profile.fullName,
                    photoUrl: profile.photoUrl,
                    radius: 32,
                    showEditBadge: true,
                    onTap: () => _changeProfilePhoto(context, profileVm),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '@${profile.username} • ${profile.category}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          profile.email,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            _StatChip(
                              icon: LucideIcons.award,
                              label: 'Lv ${profile.level}',
                            ),
                            _StatChip(
                              icon: LucideIcons.flame,
                              label: '${profile.dailyStreak}d Streak',
                            ),
                            _StatChip(
                              icon: LucideIcons.sprout,
                              label: '${activePlants.length} Tanaman',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Dark Forest Grade Tracker Style Stats Card (Image 1)
          GradeTrackerStyleStats(
            taskCompletionRate: taskRate,
            goalProgressRate: goalRate,
            gardenGrowthRate: gardenRate,
            completedTasksCount: completedTasks,
            totalMinutesStudied: goalsVm.totalMinutesLogged,
            harvestedPlantsCount: profile.harvestedCount,
          ),
          const SizedBox(height: 16),

          // Quick Menu Tiles
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(LucideIcons.scrollText, color: AppColors.terracotta),
                  title: const Text('Quest Harian'),
                  subtitle: Text(
                    '${questVm.completedCount}/${questVm.totalCount} selesai • Reset tiap hari',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (questVm.claimableCount > 0)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentOrange.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${questVm.claimableCount}',
                            style: const TextStyle(
                              color: AppColors.terracotta,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DailyQuestsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(LucideIcons.backpack, color: AppColors.primaryGreen),
                  title: const Text('Inventory Kebun'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const InventoryScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(LucideIcons.target, color: AppColors.primaryGreen),
                  title: const Text('Target & Fokus Belajar'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StudyGoalsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(LucideIcons.fileText, color: AppColors.primaryGreen),
                  title: const Text('Catatan Materi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotesScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(LucideIcons.calendarDays, color: AppColors.primaryGreen),
                  title: const Text('Kalender Akademik'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CalendarScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text(
            'Pencapaian (${profileVm.achievements.length}/8)',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          AchievementGrid(unlocked: profileVm.achievements),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primaryGreen),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

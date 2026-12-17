import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../../shared/widgets/studyplan_avatar.dart';
import '../../calendar/views/calendar_screen.dart';
import '../../daily_quests/viewmodels/daily_quest_viewmodel.dart';
import '../../daily_quests/widgets/daily_quest_home_card.dart';
import '../../garden/viewmodels/garden_viewmodel.dart';
import '../../notes/viewmodels/notes_viewmodel.dart';
import '../../notes/views/notes_screen.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';
import '../../schedule/viewmodels/schedule_viewmodel.dart';
import '../../schedule/views/schedule_form_sheet.dart';
import '../../study_goals/views/study_goals_screen.dart';
import '../../tasks/viewmodels/tasks_viewmodel.dart';
import '../../tasks/views/task_form_sheet.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/garden_summary_card.dart';
import '../widgets/hero_greeting_card.dart';
import '../widgets/quick_action_row.dart';
import '../widgets/upcoming_deadline_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  void _showQuickAddModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Cepat',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.lightGreen,
                  child: Icon(LucideIcons.checkSquare, color: AppColors.primaryGreen),
                ),
                title: const Text('Tugas Baru'),
                subtitle: const Text('Dapatkan XP & hadiah acak saat selesai'),
                onTap: () {
                  Navigator.pop(ctx);
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const TaskFormSheet(),
                  );
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.cream,
                  child: Icon(LucideIcons.calendarPlus, color: AppColors.terracotta),
                ),
                title: const Text('Jadwal Kuliah / Belajar'),
                subtitle: const Text('Tambahkan ke Academic Planner'),
                onTap: () {
                  Navigator.pop(ctx);
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const ScheduleFormSheet(),
                  );
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFDBEAFE),
                  child: Icon(LucideIcons.fileText, color: Color(0xFF2563EB)),
                ),
                title: const Text('Catatan Materi'),
                subtitle: const Text('Simpan ringkasan offline & sinkron cloud'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const NotesScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileVm = context.watch<ProfileViewModel>();
    final scheduleVm = context.watch<ScheduleViewModel>();
    final tasksVm = context.watch<TasksViewModel>();
    final gardenVm = context.watch<GardenViewModel>();
    final notesVm = context.watch<NotesViewModel>();
    final homeVm = context.read<HomeViewModel>();

    final profile = profileVm.profile;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final summary = homeVm.computeSummary(
      schedules: scheduleVm.schedules,
      tasks: tasksVm.allTasks,
      plants: gardenVm.plants,
      notesCount: notesVm.notes.length,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final use24h = profileVm.use24HourFormat;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await gardenVm.simulateNow();
            if (context.mounted) {
              await context.read<DailyQuestViewModel>().ensureTodayQuests();
            }
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              // Top bar matching Image 1 left ("Dashboard" + avatar + quick calendar/star)
              Row(
                children: [
                  StudyPlanAvatar(
                    name: profile.fullName,
                    photoUrl: profile.photoUrl,
                    radius: 20,
                    onTap: () => onNavigateTab(4),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Dashboard',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Kalender Akademik',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CalendarScreen(),
                        ),
                      );
                    },
                    icon: const Icon(LucideIcons.calendarDays),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.star,
                          size: 15,
                          color: isDark
                              ? AppColors.darkAccentNeon
                              : AppColors.primaryGreen,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${profile.xp} XP',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkAccentNeon
                                : AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              HeroGreetingCard(profile: profile, summary: summary),
              const SizedBox(height: 16),

              QuickActionRow(
                onAddTap: () => _showQuickAddModal(context),
                onTasksTap: () => onNavigateTab(2),
                onNotesTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const NotesScreen()),
                  );
                },
                onGoalsTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StudyGoalsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),

              if (summary.isCompletelyEmpty) ...[
                EmptyStateCard(
                  icon: LucideIcons.sprout,
                  title: 'Mulai Hari Produktifmu!',
                  message: AppStrings.emptyWelcomeMessage,
                  actionLabel: 'Buat Tugas Pertama',
                  onAction: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const TaskFormSheet(),
                    );
                  },
                ),
                const SizedBox(height: 18),
              ],

              DailyQuestHomeCard(onNavigateTab: onNavigateTab),
              const SizedBox(height: 16),

              // Daily Productivity Progress
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkAccentNeon.withValues(alpha: 0.16)
                        : AppColors.cardBorderLight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Progress Produktivitas Harian',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${(summary.dailyProgressRatio * 100).round()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.darkAccentNeon
                                : AppColors.heroEmerald,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: summary.dailyProgressRatio,
                        minHeight: 9,
                        backgroundColor: isDark
                            ? AppColors.darkSurfaceElevated
                            : AppColors.lightGreen.withValues(alpha: 0.6),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark
                              ? AppColors.darkAccentNeon
                              : AppColors.heroEmerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Nearest Deadline
              if (summary.nearestDeadlineTask != null) ...[
                Text(
                  'Deadline Terdekat',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                UpcomingDeadlineCard(
                  task: summary.nearestDeadlineTask!,
                  onTap: () => onNavigateTab(2),
                ),
                const SizedBox(height: 18),
              ],

              // Today's Schedule
              Row(
                children: [
                  Text(
                    'Jadwal Hari Ini',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => onNavigateTab(1),
                    child: const Text('Lihat Semua'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (summary.todaySchedules.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkAccentNeon.withValues(alpha: 0.14)
                          : AppColors.cardBorderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.calendar,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Belum ada jadwal untuk hari ini.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => const ScheduleFormSheet(),
                          );
                        },
                        child: const Text('Tambah'),
                      ),
                    ],
                  ),
                )
              else
                ...summary.todaySchedules.take(3).map(
                      (item) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Color(item.colorHex),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.subjectName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${DateTimeUtils.formatTime(item.startMinutes, use24Hour: use24h)} - '
                                    '${DateTimeUtils.formatTime(item.endMinutes, use24Hour: use24h)}'
                                    '${item.room.isNotEmpty ? ' • ${item.room}' : ''}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              LucideIcons.clock,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
              const SizedBox(height: 16),

              GardenSummaryCard(
                summary: summary,
                unlockedPlots: profile.unlockedPlots,
                onOpenGarden: () => onNavigateTab(3),
              ),
              const SizedBox(height: 16),

              // Motivational Quote
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.lightGreen.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      LucideIcons.quote,
                      size: 20,
                      color: isDark
                          ? AppColors.darkAccentNeon
                          : AppColors.primaryGreen,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        summary.quote,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                          color: isDark ? Colors.white : AppColors.primaryGreen,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

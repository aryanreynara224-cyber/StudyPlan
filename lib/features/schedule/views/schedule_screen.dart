import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/schedule_item.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../../shared/widgets/studyplan_avatar.dart';
import '../../calendar/views/calendar_screen.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';
import '../viewmodels/schedule_viewmodel.dart';
import '../widgets/hourly_timeline_view.dart';
import '../widgets/weekly_schedule_view.dart';
import 'schedule_form_sheet.dart';

/// Visual match to Image 2 Left ("Academic Planner"):
/// Forest green top header with bell, status pill, avatar;
/// Sage sub-bar with edit/add icon, < TODAY > navigator, and calendar toggle.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  Future<void> _openForm(
    BuildContext context, {
    ScheduleItem? existing,
    int? weekday,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ScheduleFormSheet(
        existing: existing,
        initialWeekday: weekday,
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Jadwal berhasil ditambahkan.'
                : 'Jadwal berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, ScheduleItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Jadwal'),
        content: Text('Hapus "${item.subjectName}" dari jadwal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<ScheduleViewModel>().deleteSchedule(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduleVm = context.watch<ScheduleViewModel>();
    final profileVm = context.watch<ProfileViewModel>();
    final profile = profileVm.profile;
    final settings = profileVm.settings;
    final use24h = profileVm.use24HourFormat;

    final selectedDate = scheduleVm.selectedDate;
    final isToday =
        DateTimeUtils.dateKey(selectedDate) == DateTimeUtils.dateKey(DateTime.now());
    final headerDateLabel = isToday
        ? 'TODAY'
        : DateTimeUtils.weekdayLabel(selectedDate.weekday).toUpperCase();

    return Scaffold(
      body: Column(
        children: [
          // Forest Green Top Planner Header (Image 2 Left)
          Container(
            padding: EdgeInsets.fromLTRB(
              18,
              MediaQuery.of(context).padding.top + 10,
              18,
              12,
            ),
            color: AppColors.plannerHeaderGreen,
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CalendarScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    LucideIcons.bell,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const Spacer(),
                // Status Pill ("focus" / "busy" / "free")
                GestureDetector(
                  onTap: () {
                    if (settings == null) return;
                    const cycle = ['focus', 'busy', 'free'];
                    final idx = cycle.indexOf(settings.statusLabel);
                    final next = cycle[(idx + 1) % cycle.length];
                    profileVm.updateSettings(
                      settings.copyWith(statusLabel: next),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: AppColors.accentOrange,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          settings?.statusLabel ?? 'focus',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                StudyPlanAvatar(
                  name: profile?.fullName ?? 'S',
                  photoUrl: profile?.photoUrl,
                  radius: 18,
                ),
              ],
            ),
          ),

          // Sage Sub-header (< TODAY >)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            color: AppColors.plannerSubHeader,
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Tambah Jadwal',
                  onPressed: () => _openForm(
                    context,
                    weekday: selectedDate.weekday,
                  ),
                  icon: const Icon(
                    LucideIcons.pencil,
                    size: 18,
                    color: AppColors.primaryGreen,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => scheduleVm.shiftDay(-1),
                  icon: const Icon(
                    LucideIcons.chevronLeft,
                    color: AppColors.primaryGreen,
                  ),
                ),
                GestureDetector(
                  onTap: () => scheduleVm.selectDate(DateTime.now()),
                  child: Column(
                    children: [
                      Text(
                        headerDateLabel,
                        style: const TextStyle(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        DateTimeUtils.formatDayDate(selectedDate),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => scheduleVm.shiftDay(1),
                  icon: const Icon(
                    LucideIcons.chevronRight,
                    color: AppColors.primaryGreen,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: scheduleVm.isWeeklyView
                      ? 'Tampilan Harian'
                      : 'Tampilan Mingguan',
                  onPressed: scheduleVm.toggleWeeklyView,
                  icon: Icon(
                    scheduleVm.isWeeklyView
                        ? LucideIcons.clock
                        : LucideIcons.calendarRange,
                    size: 20,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
          ),

          // Body
          Expanded(
            child: scheduleVm.isWeeklyView
                ? WeeklyScheduleView(
                    schedules: scheduleVm.schedules,
                    use24Hour: use24h,
                    onEdit: (item) => _openForm(context, existing: item),
                    onDelete: (item) => _confirmDelete(context, item),
                    onAddForWeekday: (w) => _openForm(context, weekday: w),
                  )
                : scheduleVm.schedulesForSelectedDate.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: EmptyStateCard(
                            icon: LucideIcons.calendarClock,
                            title: 'Belum Ada Jadwal',
                            message:
                                'Tambahkan jadwal mata kuliah, kelas, atau sesi belajar untuk hari ${DateTimeUtils.weekdayLabel(selectedDate.weekday)}.',
                            actionLabel: 'Tambah Jadwal',
                            onAction: () => _openForm(
                              context,
                              weekday: selectedDate.weekday,
                            ),
                          ),
                        ),
                      )
                    : HourlyTimelineView(
                        items: scheduleVm.schedulesForSelectedDate,
                        selectedDateKey: DateTimeUtils.dateKey(selectedDate),
                        use24Hour: use24h,
                        onToggleStatus: scheduleVm.cycleStatusForSelectedDate,
                        onEdit: (item) => _openForm(context, existing: item),
                        onDelete: (item) => _confirmDelete(context, item),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, weekday: selectedDate.weekday),
        child: const Icon(LucideIcons.plus),
      ),
    );
  }
}

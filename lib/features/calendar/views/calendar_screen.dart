import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/academic_event.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../schedule/viewmodels/schedule_viewmodel.dart';
import '../../tasks/viewmodels/tasks_viewmodel.dart';
import '../viewmodels/calendar_viewmodel.dart';
import '../widgets/calendar_event_tile.dart';
import 'event_form_sheet.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _format = CalendarFormat.month;

  void _openForm({AcademicEvent? existing, required DateTime initialDate}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          EventFormSheet(existing: existing, initialDate: initialDate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calVm = context.watch<CalendarViewModel>();
    final scheduleVm = context.watch<ScheduleViewModel>();
    final tasksVm = context.watch<TasksViewModel>();
    final selectedDay = calVm.selectedDay;
    final dayKey = DateTimeUtils.dateKey(selectedDay);

    final dayEvents = calVm.eventsForDay(selectedDay);
    final daySchedules = scheduleVm.schedulesForWeekday(selectedDay.weekday);
    final dayTasks = tasksVm.allTasks
        .where((t) => DateTimeUtils.dateKey(t.deadline) == dayKey)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Akademik'),
        actions: [
          IconButton(
            tooltip: _format == CalendarFormat.month
                ? 'Mode Mingguan'
                : 'Mode Bulanan',
            onPressed: () {
              setState(() {
                _format = _format == CalendarFormat.month
                    ? CalendarFormat.week
                    : CalendarFormat.month;
              });
            },
            icon: Icon(
              _format == CalendarFormat.month
                  ? LucideIcons.calendarRange
                  : LucideIcons.calendarDays,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TableCalendar<Object>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2035, 12, 31),
                focusedDay: calVm.focusedDay,
                calendarFormat: _format,
                selectedDayPredicate: (day) => isSameDay(day, selectedDay),
                onFormatChanged: (fmt) => setState(() => _format = fmt),
                onDaySelected: calVm.selectDay,
                eventLoader: (day) {
                  final k = DateTimeUtils.dateKey(day);
                  return [
                    ...calVm.eventsForDay(day),
                    ...tasksVm.allTasks
                        .where((t) => DateTimeUtils.dateKey(t.deadline) == k),
                  ];
                },
                calendarStyle: const CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppColors.accentOrange,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: AppColors.heroEmerald,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            DateTimeUtils.formatDayDate(selectedDay),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          if (dayEvents.isEmpty && daySchedules.isEmpty && dayTasks.isEmpty)
            EmptyStateCard(
              icon: LucideIcons.calendar,
              title: 'Belum Ada Kegiatan',
              message:
                  'Belum ada ujian, acara akademik, atau deadline pada tanggal ini.',
              actionLabel: 'Tambah Acara',
              onAction: () => _openForm(initialDate: selectedDay),
            ),
          ...dayEvents.map(
            (ev) => CalendarEventTile(
              event: ev,
              onEdit: () =>
                  _openForm(existing: ev, initialDate: selectedDay),
              onDelete: () => calVm.deleteEvent(ev.id),
            ),
          ),
          if (dayTasks.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Deadline Tugas',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            const SizedBox(height: 6),
            ...dayTasks.map(
              (t) => ListTile(
                tileColor: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: Icon(
                  t.isCompleted
                      ? LucideIcons.checkCircle2
                      : LucideIcons.alertCircle,
                  color: t.isCompleted
                      ? AppColors.success
                      : AppColors.accentOrange,
                ),
                title: Text(t.title),
                subtitle: Text(t.category),
              ),
            ),
          ],
          if (daySchedules.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Jadwal Rutin',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            const SizedBox(height: 6),
            ...daySchedules.map(
              (s) => ListTile(
                tileColor: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: CircleAvatar(
                  backgroundColor: Color(s.colorHex),
                  radius: 14,
                ),
                title: Text(s.subjectName),
                subtitle: Text(
                  '${DateTimeUtils.formatTime(s.startMinutes)} - ${DateTimeUtils.formatTime(s.endMinutes)}',
                ),
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(initialDate: selectedDay),
        child: const Icon(LucideIcons.plus),
      ),
    );
  }
}

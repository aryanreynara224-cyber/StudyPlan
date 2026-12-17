import 'package:flutter/foundation.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/garden_plant.dart';
import '../../../data/models/schedule_item.dart';
import '../../../data/models/task_item.dart';

class HomeSummary {
  const HomeSummary({
    required this.greeting,
    required this.formattedDate,
    required this.dueTodayCount,
    required this.activeTaskCount,
    required this.completedTaskCount,
    required this.todaySchedules,
    required this.nearestDeadlineTask,
    required this.dailyProgressRatio,
    required this.activePlantsCount,
    required this.plantsNeedingWater,
    required this.bloomingPlantsCount,
    required this.quote,
    required this.isCompletelyEmpty,
  });

  final String greeting;
  final String formattedDate;
  final int dueTodayCount;
  final int activeTaskCount;
  final int completedTaskCount;
  final List<ScheduleItem> todaySchedules;
  final TaskItem? nearestDeadlineTask;
  final double dailyProgressRatio;
  final int activePlantsCount;
  final int plantsNeedingWater;
  final int bloomingPlantsCount;
  final String quote;
  final bool isCompletelyEmpty;
}

class HomeViewModel extends ChangeNotifier {
  HomeSummary computeSummary({
    required List<ScheduleItem> schedules,
    required List<TaskItem> tasks,
    required List<GardenPlant> plants,
    required int notesCount,
  }) {
    final now = DateTime.now();
    final todayKey = DateTimeUtils.dateKey(now);

    final todaySchedules = schedules
        .where((s) => s.weekday == now.weekday)
        .toList()
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

    final pending = tasks.where((t) => !t.isCompleted).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    final completed = tasks.where((t) => t.isCompleted).toList();

    final dueTodayCount = pending
        .where((t) => DateTimeUtils.dateKey(t.deadline) == todayKey)
        .length;

    final completedTodayCount = completed
        .where((t) =>
            t.completedAt != null &&
            DateTimeUtils.dateKey(t.completedAt!) == todayKey)
        .length;

    final totalTodayWeight = dueTodayCount + completedTodayCount;
    final dailyProgressRatio = totalTodayWeight > 0
        ? (completedTodayCount / totalTodayWeight).clamp(0.0, 1.0)
        : (completed.isNotEmpty && tasks.isNotEmpty
            ? (completed.length / tasks.length).clamp(0.0, 1.0)
            : 0.0);

    final activePlants = plants.where((p) => !p.isHarvested).toList();
    final needingWater = activePlants.where((p) => p.needsWater).length;
    final blooming = activePlants.where((p) => p.isReadyToHarvest).length;

    final quoteIndex =
        (now.day + now.month) % AppStrings.motivationalQuotes.length;

    final isEmpty = schedules.isEmpty &&
        tasks.isEmpty &&
        activePlants.isEmpty &&
        notesCount == 0;

    return HomeSummary(
      greeting: DateTimeUtils.greetingForHour(now.hour),
      formattedDate: DateTimeUtils.formatDayDate(now),
      dueTodayCount: dueTodayCount,
      activeTaskCount: pending.length,
      completedTaskCount: completed.length,
      todaySchedules: todaySchedules,
      nearestDeadlineTask: pending.isNotEmpty ? pending.first : null,
      dailyProgressRatio: dailyProgressRatio,
      activePlantsCount: activePlants.length,
      plantsNeedingWater: needingWater,
      bloomingPlantsCount: blooming,
      quote: AppStrings.motivationalQuotes[quoteIndex],
      isCompletelyEmpty: isEmpty,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/study_goal.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../viewmodels/study_goals_viewmodel.dart';
import '../widgets/focus_timer_card.dart';
import '../widgets/productivity_chart_card.dart';
import 'goal_form_sheet.dart';

class StudyGoalsScreen extends StatelessWidget {
  const StudyGoalsScreen({super.key});

  void _openForm(BuildContext context, {StudyGoal? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => GoalFormSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StudyGoalsViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Target & Fokus Belajar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          const FocusTimerCard(),
          const SizedBox(height: 16),
          ProductivityChartCard(days: vm.last7DaysProductivity()),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                'Target Belajar',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _openForm(context),
                icon: const Icon(LucideIcons.plus, size: 16),
                label: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (vm.goals.isEmpty)
            EmptyStateCard(
              icon: LucideIcons.target,
              title: 'Belum Ada Target Belajar',
              message:
                  'Buat target harian atau mingguan, lalu jalankan timer fokus untuk mengisi progress otomatis.',
              actionLabel: 'Buat Target',
              onAction: () => _openForm(context),
            )
          else
            ...vm.goals.map(
              (goal) => Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            goal.isWeekly ? 'Mingguan' : 'Harian',
                            style: const TextStyle(
                              color: AppColors.primaryGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            goal.subject,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Fokus ke Target Ini',
                          onPressed: () {
                            vm.configureTimer(
                              minutes: 25,
                              goalId: goal.id,
                              subject: goal.subject,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Timer diarahkan ke "${goal.title}"',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(LucideIcons.playCircle, size: 19),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => vm.deleteGoal(goal.id),
                          icon: const Icon(LucideIcons.trash2, size: 17),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      goal.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${goal.loggedMinutes} / ${goal.targetMinutes} menit',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${(goal.progressRatio * 100).round()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.darkAccentNeon
                                : AppColors.heroEmerald,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: goal.progressRatio,
                        minHeight: 8,
                        backgroundColor: AppColors.lightGreen.withValues(alpha: 0.45),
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
            ),
          if (vm.sessions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Riwayat Belajar (${vm.totalMinutesLogged} menit total)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            ...vm.sessions.take(10).map(
                  (s) => ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.lightGreen,
                      child: Icon(
                        LucideIcons.bookOpenCheck,
                        color: AppColors.primaryGreen,
                        size: 18,
                      ),
                    ),
                    title: Text('${s.subject} • ${s.durationMinutes} menit'),
                    subtitle: Text(DateTimeUtils.formatDayDate(s.completedAt)),
                    trailing: Text(
                      '+${s.xpEarned} XP',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(LucideIcons.plus),
      ),
    );
  }
}

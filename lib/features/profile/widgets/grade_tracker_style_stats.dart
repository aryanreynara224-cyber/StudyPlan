import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Matches the Dark Forest "Grade Tracker" progress visual in Image 1.
class GradeTrackerStyleStats extends StatelessWidget {
  const GradeTrackerStyleStats({
    super.key,
    required this.taskCompletionRate,
    required this.goalProgressRate,
    required this.gardenGrowthRate,
    required this.completedTasksCount,
    required this.totalMinutesStudied,
    required this.harvestedPlantsCount,
  });

  final double taskCompletionRate;
  final double goalProgressRate;
  final double gardenGrowthRate;
  final int completedTasksCount;
  final int totalMinutesStudied;
  final int harvestedPlantsCount;

  @override
  Widget build(BuildContext context) {
    final overall =
        ((taskCompletionRate + goalProgressRate + gardenGrowthRate) / 3.0)
            .clamp(0.0, 1.0);
    final overallPct = (overall * 100).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.darkAccentNeon.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overall Productivity',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$overallPct%',
                style: const TextStyle(
                  color: AppColors.darkAccentNeon,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text(
                  'Skor Produktivitas',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Segmented progress bar matching Image 1
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: overall,
              minHeight: 8,
              backgroundColor: AppColors.darkSurfaceElevated,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.darkAccentNeon,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _TrackerRow(
            title: 'Penyelesaian Tugas',
            subtitle: '$completedTasksCount tugas selesai',
            ratio: taskCompletionRate,
          ),
          const SizedBox(height: 10),
          _TrackerRow(
            title: 'Target Belajar',
            subtitle: '$totalMinutesStudied menit fokus tercatat',
            ratio: goalProgressRate,
          ),
          const SizedBox(height: 10),
          _TrackerRow(
            title: 'Kebun Virtual',
            subtitle: '$harvestedPlantsCount tanaman dipanen',
            ratio: gardenGrowthRate,
          ),
        ],
      ),
    );
  }
}

class _TrackerRow extends StatelessWidget {
  const _TrackerRow({
    required this.title,
    required this.subtitle,
    required this.ratio,
  });

  final String title;
  final String subtitle;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final pct = (ratio * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$pct%',
                  style: const TextStyle(
                    color: AppColors.darkAccentNeon,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: AppColors.darkSurfaceElevated,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.darkAccentNeon,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

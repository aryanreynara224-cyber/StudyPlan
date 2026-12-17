import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../viewmodels/home_viewmodel.dart';

class GardenSummaryCard extends StatelessWidget {
  const GardenSummaryCard({
    super.key,
    required this.summary,
    required this.unlockedPlots,
    required this.onOpenGarden,
  });

  final HomeSummary summary;
  final int unlockedPlots;
  final VoidCallback onOpenGarden;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onOpenGarden,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.cream,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppColors.darkAccentNeon.withValues(alpha: 0.2)
                : AppColors.accentOrange.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.lightGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                LucideIcons.flower2,
                color: isDark
                    ? AppColors.darkAccentNeon
                    : AppColors.primaryGreen,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kebun Virtualmu',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    summary.activePlantsCount == 0
                        ? 'Belum ada tanaman ($unlockedPlots lahan siap ditanami)'
                        : '${summary.activePlantsCount} tanaman tumbuh • '
                            '${summary.bloomingPlantsCount} siap panen'
                            '${summary.plantsNeedingWater > 0 ? ' • ${summary.plantsNeedingWater} perlu disiram' : ''}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? Colors.white70 : AppColors.parchmentText,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}

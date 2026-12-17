import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/achievement_catalog.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/achievement_item.dart';

class AchievementGrid extends StatelessWidget {
  const AchievementGrid({super.key, required this.unlocked});

  final List<UserAchievement> unlocked;

  IconData _iconFor(String name) {
    switch (name) {
      case 'check_circle':
        return LucideIcons.checkCircle2;
      case 'award':
        return LucideIcons.award;
      case 'flame':
        return LucideIcons.flame;
      case 'zap':
        return LucideIcons.zap;
      case 'sprout':
        return LucideIcons.sprout;
      case 'flower':
        return LucideIcons.flower2;
      case 'trees':
        return LucideIcons.trees;
      case 'clock':
        return LucideIcons.clock;
      default:
        return LucideIcons.star;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlockedIds = unlocked.map((e) => e.achievementId).toSet();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.55,
      ),
      itemCount: AchievementCatalog.all.length,
      itemBuilder: (context, idx) {
        final def = AchievementCatalog.all[idx];
        final isUnlocked = unlockedIds.contains(def.id);

        return Opacity(
          opacity: isUnlocked ? 1.0 : 0.48,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isUnlocked
                  ? (isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.lightGreen.withValues(alpha: 0.7))
                  : (isDark ? AppColors.darkSurface : AppColors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isUnlocked
                    ? AppColors.heroEmerald
                    : AppColors.cardBorderLight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(
                      _iconFor(def.iconName),
                      size: 18,
                      color: isUnlocked
                          ? AppColors.heroEmerald
                          : AppColors.textMuted,
                    ),
                    const Spacer(),
                    Text(
                      '+${def.xpReward} XP',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: isUnlocked
                            ? AppColors.primaryGreen
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  def.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
                Text(
                  def.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

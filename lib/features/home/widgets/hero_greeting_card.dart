import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/user_profile.dart';
import '../viewmodels/home_viewmodel.dart';

class HeroGreetingCard extends StatelessWidget {
  const HeroGreetingCard({
    super.key,
    required this.profile,
    required this.summary,
  });

  final UserProfile profile;
  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final firstName = profile.fullName.trim().split(' ').first;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroEmerald, AppColors.primaryGreen],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${summary.greeting}, $firstName',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary.formattedDate,
                      style: TextStyle(
                        color: AppColors.lightGreen.withValues(alpha: 0.92),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.flame,
                      color: AppColors.accentOrange,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${profile.dailyStreak} Hari',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // 3 Circular Stat Indicators matching reference image ("Due Today", "Active", "Completed")
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _CircleStat(
                icon: LucideIcons.clock,
                value: summary.dueTodayCount.toString(),
                label: 'Due Today',
                ringColor: AppColors.accentOrange,
              ),
              _CircleStat(
                icon: LucideIcons.refreshCw,
                value: summary.activeTaskCount.toString(),
                label: 'Aktif',
                ringColor: AppColors.lightGreen,
              ),
              _CircleStat(
                icon: LucideIcons.checkCircle2,
                value: summary.completedTaskCount.toString(),
                label: 'Selesai',
                ringColor: AppColors.darkAccentNeon,
              ),
            ],
          ),
          const SizedBox(height: 18),
          // XP & Level bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Level ${profile.level} • ${profile.category}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${profile.xpIntoCurrentLevel}/${profile.xpForNextLevel} XP',
                      style: const TextStyle(
                        color: AppColors.lightGreen,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: profile.levelProgressRatio,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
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

class _CircleStat extends StatelessWidget {
  const _CircleStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.ringColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color ringColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: Border.all(
              color: ringColor.withValues(alpha: 0.85),
              width: 2,
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

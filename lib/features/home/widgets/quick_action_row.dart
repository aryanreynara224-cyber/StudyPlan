import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';

class QuickActionRow extends StatelessWidget {
  const QuickActionRow({
    super.key,
    required this.onAddTap,
    required this.onTasksTap,
    required this.onNotesTap,
    required this.onGoalsTap,
  });

  final VoidCallback onAddTap;
  final VoidCallback onTasksTap;
  final VoidCallback onNotesTap;
  final VoidCallback onGoalsTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? AppColors.darkAccentNeon.withValues(alpha: 0.15)
              : AppColors.cardBorderLight,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.primaryGreen.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ActionPill(
            icon: LucideIcons.plus,
            label: 'Add',
            bgColor: const Color(0xFFEDE9FE),
            iconColor: const Color(0xFF7C3AED),
            onTap: onAddTap,
          ),
          _ActionPill(
            icon: LucideIcons.listTodo,
            label: 'Tasks',
            bgColor: const Color(0xFFFFEDD5),
            iconColor: AppColors.terracotta,
            onTap: onTasksTap,
          ),
          _ActionPill(
            icon: LucideIcons.fileText,
            label: 'Notes',
            bgColor: AppColors.lightGreen,
            iconColor: AppColors.primaryGreen,
            onTap: onNotesTap,
          ),
          _ActionPill(
            icon: LucideIcons.target,
            label: 'Goals',
            bgColor: const Color(0xFFDBEAFE),
            iconColor: const Color(0xFF2563EB),
            onTap: onGoalsTap,
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/constants/app_colors.dart';

class LevelUpDialog extends StatelessWidget {
  const LevelUpDialog({
    super.key,
    required this.newLevel,
    required this.unlockedPlots,
  });

  final int newLevel;
  final int unlockedPlots;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.heroEmerald, AppColors.primaryGreen],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGreen.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.accentOrange.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accentOrange, width: 2.5),
              ),
              child: const Icon(
                LucideIcons.sparkles,
                color: AppColors.accentOrange,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'NAIK LEVEL!',
              style: TextStyle(
                color: AppColors.lightGreen,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Level $newLevel',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Luar biasa! Produktivitasmu membuka $unlockedPlots lahan kebun virtual gratis.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentOrange,
                  foregroundColor: AppColors.textPrimary,
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Lanjutkan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

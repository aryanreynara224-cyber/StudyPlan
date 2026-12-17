import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/constants/app_colors.dart';

/// Top HUD overlay matching Image 1 Right ("Level X" pill, menu, status pill, alerts).
class GardenHudOverlay extends StatelessWidget {
  const GardenHudOverlay({
    super.key,
    required this.level,
    required this.activeCount,
    required this.thirstyCount,
    required this.soundEnabled,
    required this.onToggleSound,
    required this.onOpenInventory,
    required this.onOpenCollection,
    required this.onRefreshSimulation,
  });

  final int level;
  final int activeCount;
  final int thirstyCount;
  final bool soundEnabled;
  final VoidCallback onToggleSound;
  final VoidCallback onOpenInventory;
  final VoidCallback onOpenCollection;
  final VoidCallback onRefreshSimulation;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top + 8;
    return Positioned(
      top: topPad,
      left: 14,
      right: 14,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column: Level Badge + Inventory button
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.gem,
                      color: Color(0xFFEC4899),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Level $level',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HudCircleButton(
                    icon: LucideIcons.backpack,
                    tooltip: 'Inventory',
                    onTap: onOpenInventory,
                  ),
                  const SizedBox(width: 8),
                  _HudCircleButton(
                    icon: soundEnabled
                        ? LucideIcons.volume2
                        : LucideIcons.volumeX,
                    tooltip: soundEnabled
                        ? 'Matikan Suara Kebun'
                        : 'Aktifkan Suara Kebun',
                    bgColor: soundEnabled
                        ? null
                        : Colors.white.withValues(alpha: 0.78),
                    iconColor: soundEnabled
                        ? AppColors.primaryGreen
                        : AppColors.textSecondary,
                    onTap: onToggleSound,
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          // Right column: Garden summary pill + Water Alert + Refresh
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.sprout,
                      color: AppColors.heroEmerald,
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$activeCount Tumbuh',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (thirstyCount > 0) ...[
                    _HudCircleButton(
                      icon: LucideIcons.droplets,
                      badgeText: '$thirstyCount',
                      bgColor: const Color(0xFF0EA5E9),
                      iconColor: Colors.white,
                      tooltip: 'Butuh Disiram',
                      onTap: onRefreshSimulation,
                    ),
                    const SizedBox(width: 8),
                  ],
                  _HudCircleButton(
                    icon: LucideIcons.bookOpen,
                    tooltip: 'Koleksi Tanaman',
                    onTap: onOpenCollection,
                  ),
                  const SizedBox(width: 8),
                  _HudCircleButton(
                    icon: LucideIcons.refreshCw,
                    tooltip: 'Perbarui Simulasi',
                    onTap: onRefreshSimulation,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HudCircleButton extends StatelessWidget {
  const _HudCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeText,
    this.bgColor,
    this.iconColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final String? badgeText;
  final Color? bgColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bgColor ?? Colors.white.withValues(alpha: 0.92),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 18,
                color: iconColor ?? AppColors.primaryGreen,
              ),
            ),
            if (badgeText != null)
              Positioned(
                top: -4,
                right: -4,
                child: CircleAvatar(
                  radius: 9,
                  backgroundColor: AppColors.danger,
                  child: Text(
                    badgeText!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

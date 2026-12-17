import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/daily_quest_catalog.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../inventory/views/inventory_screen.dart';
import '../../inventory/widgets/inventory_item_artwork.dart';
import '../../tasks/widgets/reward_reveal_dialog.dart';
import '../viewmodels/daily_quest_viewmodel.dart';
import '../views/daily_quests_screen.dart';

class DailyQuestHomeCard extends StatelessWidget {
  const DailyQuestHomeCard({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  String _formatCountdown(Duration d) {
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60);
    return 'Reset ${hours}j ${mins}m';
  }

  Future<void> _claimMandatoryLogin(
    BuildContext context,
    DailyQuestViewModel vm,
  ) async {
    final quest = vm.mandatoryLoginQuest;
    if (quest == null || !quest.canClaim) return;

    final reward = await vm.claimReward(DailyQuestCatalog.mandatoryLoginQuestId);
    if (reward != null && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (_) => RewardRevealDialog(
          reward: reward,
          heading: 'Hadiah Login Harian!',
          quantity: quest.rewardQuantity,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DailyQuestViewModel>();
    final quests = vm.quests;
    if (quests.isEmpty && !vm.isLoading) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loginQuest = vm.mandatoryLoginQuest;
    final loginRewardItem = loginQuest != null
        ? PlantCatalog.findItem(loginQuest.rewardItemId)
        : null;
    final total = vm.totalCount;
    final completed = vm.completedCount;
    final ratio = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: vm.claimableCount > 0
              ? AppColors.accentOrange.withValues(alpha: 0.7)
              : (isDark
                  ? AppColors.darkAccentNeon.withValues(alpha: 0.16)
                  : AppColors.cardBorderLight),
          width: vm.claimableCount > 0 ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  LucideIcons.scrollText,
                  size: 18,
                  color: AppColors.terracotta,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quest Harian',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${_formatCountdown(vm.timeUntilReset())} • $completed/$total selesai',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (vm.claimableCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${vm.claimableCount} Hadiah',
                    style: const TextStyle(
                      color: AppColors.terracotta,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightGreen.withValues(alpha: 0.6),
              valueColor: AlwaysStoppedAnimation<Color>(
                isDark ? AppColors.darkAccentNeon : AppColors.heroEmerald,
              ),
            ),
          ),
          if (loginQuest != null && loginQuest.canClaim) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.parchmentBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.accentOrange.withValues(alpha: 0.55),
                ),
              ),
              child: Row(
                children: [
                  if (loginRewardItem != null)
                    InventoryItemArtwork(item: loginRewardItem, size: 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.terracotta,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'WAJIB',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Absen Login Harian',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${loginQuest.rewardQuantity}x ${loginRewardItem?.name ?? loginQuest.rewardItemId} • +${loginQuest.xpReward} XP',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _claimMandatoryLogin(context, vm),
                    child: const Text(
                      'Klaim',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const InventoryScreen(),
                    ),
                  );
                },
                icon: const Icon(LucideIcons.backpack, size: 16),
                label: const Text('Inventory'),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DailyQuestsScreen(
                        onNavigateTab: onNavigateTab,
                      ),
                    ),
                  );
                },
                icon: const Icon(LucideIcons.chevronRight, size: 16),
                label: const Text('Lihat Semua Quest'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

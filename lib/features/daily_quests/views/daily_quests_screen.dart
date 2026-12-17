import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/daily_quest_catalog.dart';
import '../../../core/constants/plant_catalog.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/daily_quest.dart';
import '../../inventory/views/inventory_screen.dart';
import '../../inventory/widgets/inventory_item_artwork.dart';
import '../../notes/views/notes_screen.dart';
import '../../study_goals/views/study_goals_screen.dart';
import '../../tasks/widgets/reward_reveal_dialog.dart';
import '../viewmodels/daily_quest_viewmodel.dart';

class DailyQuestsScreen extends StatefulWidget {
  const DailyQuestsScreen({
    super.key,
    this.onNavigateTab,
  });

  final ValueChanged<int>? onNavigateTab;

  @override
  State<DailyQuestsScreen> createState() => _DailyQuestsScreenState();
}

class _DailyQuestsScreenState extends State<DailyQuestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DailyQuestViewModel>().ensureTodayQuests();
      }
    });
  }

  String _formatCountdown(Duration d) {
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60);
    return '$hours jam $mins menit';
  }

  Future<void> _claimQuest(DailyQuest quest) async {
    final vm = context.read<DailyQuestViewModel>();
    final drop = await vm.claimReward(quest.questId);
    if (drop != null && mounted) {
      await showDialog<void>(
        context: context,
        builder: (_) => RewardRevealDialog(
          reward: drop,
          heading: quest.isMandatory
              ? 'Hadiah Login Harian!'
              : 'Hadiah Quest Harian!',
          quantity: quest.rewardQuantity,
        ),
      );
    }
  }

  Future<void> _claimAll() async {
    final vm = context.read<DailyQuestViewModel>();
    final drops = await vm.claimAllAvailable();
    if (!mounted || drops.isEmpty) return;
    if (drops.length == 1) {
      await showDialog<void>(
        context: context,
        builder: (_) => RewardRevealDialog(
          reward: drops.first,
          heading: 'Hadiah Quest Harian!',
        ),
      );
      return;
    }

    final totalXp = drops.fold<int>(0, (sum, d) => sum + d.xpGained);
    final names = drops
        .map((d) => PlantCatalog.findItem(d.itemId)?.name ?? d.itemId)
        .join(', ');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${drops.length} hadiah diklaim (+$totalXp XP) ke Inventory: $names',
        ),
      ),
    );
  }

  void _navigateToActivity(DailyQuestType type) {
    switch (type) {
      case DailyQuestType.login:
        break;
      case DailyQuestType.completeTask:
        if (widget.onNavigateTab != null) {
          Navigator.of(context).pop();
          widget.onNavigateTab!(2);
        }
      case DailyQuestType.studyMinutes:
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StudyGoalsScreen()),
        );
      case DailyQuestType.gardenCare:
        if (widget.onNavigateTab != null) {
          Navigator.of(context).pop();
          widget.onNavigateTab!(3);
        }
      case DailyQuestType.academicActivity:
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NotesScreen()),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DailyQuestViewModel>();
    final quests = vm.quests;
    final now = DateTime.now();
    final ratio = vm.totalCount > 0
        ? (vm.completedCount / vm.totalCount).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quest Harian'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const InventoryScreen(),
                ),
              );
            },
            icon: const Icon(LucideIcons.backpack, size: 18),
            label: const Text('Inventory'),
          ),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => vm.ensureTodayQuests(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  // Summary Banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.heroEmerald, AppColors.primaryGreen],
                      ),
                      borderRadius: BorderRadius.circular(22),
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
                                  const Text(
                                    'Misi Hari Ini',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateTimeUtils.formatDayDate(now),
                                    style: TextStyle(
                                      color: AppColors.lightGreen
                                          .withValues(alpha: 0.92),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.refreshCw,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Reset ${_formatCountdown(vm.timeUntilReset())}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Text(
                              '${vm.completedCount}/${vm.totalCount} Selesai',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${vm.claimedCount} Diklaim',
                              style: const TextStyle(
                                color: AppColors.lightGreen,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 8,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.darkAccentNeon,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Quest direset setiap hari pukul 00:00 dan bisa dikerjakan ulang keesokan harinya untuk mengisi inventory kebun.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 11.5,
                          ),
                        ),
                        if (vm.claimableCount > 1) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentOrange,
                                foregroundColor: AppColors.textPrimary,
                              ),
                              onPressed: _claimAll,
                              icon: const Icon(LucideIcons.gift, size: 17),
                              label: Text(
                                'Klaim Semua Hadiah (${vm.claimableCount})',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  ...quests.map(
                    (quest) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _DailyQuestCard(
                        quest: quest,
                        onClaim: () => _claimQuest(quest),
                        onGoDo: quest.type == DailyQuestType.login
                            ? null
                            : () => _navigateToActivity(quest.type),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _DailyQuestCard extends StatelessWidget {
  const _DailyQuestCard({
    required this.quest,
    required this.onClaim,
    this.onGoDo,
  });

  final DailyQuest quest;
  final VoidCallback onClaim;
  final VoidCallback? onGoDo;

  IconData _iconForType(DailyQuestType type) {
    switch (type) {
      case DailyQuestType.login:
        return LucideIcons.logIn;
      case DailyQuestType.completeTask:
        return LucideIcons.checkSquare;
      case DailyQuestType.studyMinutes:
        return LucideIcons.timer;
      case DailyQuestType.gardenCare:
        return LucideIcons.sprout;
      case DailyQuestType.academicActivity:
        return LucideIcons.bookOpen;
    }
  }

  Color _rarityColor(ItemRarity r) {
    switch (r) {
      case ItemRarity.common:
        return AppColors.rarityCommon;
      case ItemRarity.uncommon:
        return AppColors.rarityUncommon;
      case ItemRarity.rare:
        return AppColors.rarityRare;
      case ItemRarity.epic:
        return AppColors.rarityEpic;
      case ItemRarity.legendary:
        return AppColors.rarityLegendary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rewardItem = PlantCatalog.findItem(quest.rewardItemId);
    final rarityColor = _rarityColor(rewardItem?.rarity ?? ItemRarity.common);

    final progressLabel = quest.type == DailyQuestType.studyMinutes
        ? '${quest.currentCount}/${quest.targetCount} menit'
        : '${quest.currentCount}/${quest.targetCount}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: quest.canClaim
              ? AppColors.accentOrange
              : (quest.isMandatory
                  ? AppColors.terracotta.withValues(alpha: 0.4)
                  : (isDark
                      ? AppColors.darkAccentNeon.withValues(alpha: 0.16)
                      : AppColors.cardBorderLight)),
          width: quest.canClaim ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: quest.isClaimed
                    ? AppColors.lightGreen
                    : (quest.isMandatory
                        ? const Color(0xFFFFEDD5)
                        : AppColors.lightGreen.withValues(alpha: 0.7)),
                child: Icon(
                  _iconForType(quest.type),
                  size: 19,
                  color: quest.isMandatory
                      ? AppColors.terracotta
                      : AppColors.primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (quest.isMandatory) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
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
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            quest.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quest.description,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: quest.progressRatio,
                    minHeight: 7,
                    backgroundColor: isDark
                        ? AppColors.darkSurfaceElevated
                        : AppColors.lightGreen.withValues(alpha: 0.55),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      quest.isCompleted
                          ? AppColors.success
                          : (isDark
                              ? AppColors.darkAccentNeon
                              : AppColors.heroEmerald),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                progressLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.parchmentBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                if (rewardItem != null)
                  InventoryItemArtwork(item: rewardItem, size: 38),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${quest.rewardQuantity}x ${rewardItem?.name ?? quest.rewardItemId}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            (rewardItem?.rarity.name ?? 'common').toUpperCase(),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: rarityColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+${quest.xpReward} XP',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (quest.canClaim)
                  ElevatedButton(
                    onPressed: onClaim,
                    child: const Text('Klaim Hadiah'),
                  )
                else if (quest.isClaimed)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.check,
                          size: 14,
                          color: AppColors.primaryGreen,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Diklaim',
                          style: TextStyle(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (onGoDo != null)
                  OutlinedButton(
                    onPressed: onGoDo,
                    child: const Text('Kerjakan'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

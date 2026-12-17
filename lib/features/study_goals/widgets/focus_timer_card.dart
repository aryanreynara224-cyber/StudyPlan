import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../viewmodels/study_goals_viewmodel.dart';

class FocusTimerCard extends StatelessWidget {
  const FocusTimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StudyGoalsViewModel>();
    final mins = (vm.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (vm.remainingSeconds % 60).toString().padLeft(2, '0');
    final totalSecs = vm.timerTargetMinutes * 60;
    final progress = totalSecs > 0
        ? (1.0 - (vm.remainingSeconds / totalSecs)).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryGreen, Color(0xFF153225)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(LucideIcons.timer, color: AppColors.lightGreen, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Timer Fokus Belajar',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              Text(
                '${vm.timerTargetMinutes} mnt',
                style: const TextStyle(
                  color: AppColors.lightGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 136,
                height: 136,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 9,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.darkAccentNeon,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$mins:$secs',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    vm.timerSubject,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [15, 25, 45, 60].map((m) {
              final selected = vm.timerTargetMinutes == m;
              return ChoiceChip(
                label: Text('${m}m'),
                selected: selected,
                onSelected: vm.isTimerRunning
                    ? null
                    : (_) => vm.configureTimer(minutes: m),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkAccentNeon,
                  foregroundColor: AppColors.darkBg,
                ),
                onPressed: () {
                  if (vm.isTimerRunning) {
                    vm.pauseTimer();
                  } else {
                    vm.startTimer(
                      onCompleted: () {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Sesi belajar selesai! XP & durasi belajar tercatat.',
                              ),
                            ),
                          );
                        }
                      },
                    );
                  }
                },
                icon: Icon(
                  vm.isTimerRunning ? LucideIcons.pause : LucideIcons.play,
                  size: 18,
                ),
                label: Text(vm.isTimerRunning ? 'Jeda' : 'Mulai Fokus'),
              ),
              const SizedBox(width: 10),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  foregroundColor: Colors.white,
                ),
                onPressed: vm.resetTimer,
                icon: const Icon(LucideIcons.rotateCcw, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../viewmodels/auth_viewmodel.dart';

class OnboardingCategoryScreen extends StatefulWidget {
  const OnboardingCategoryScreen({super.key});

  @override
  State<OnboardingCategoryScreen> createState() =>
      _OnboardingCategoryScreenState();
}

class _OnboardingCategoryScreenState extends State<OnboardingCategoryScreen> {
  String _selected = 'Mahasiswa';

  IconData _iconFor(String cat) {
    switch (cat) {
      case 'Pelajar':
        return LucideIcons.bookOpen;
      case 'Mahasiswa':
        return LucideIcons.graduationCap;
      case 'Pekerja':
        return LucideIcons.briefcase;
      default:
        return LucideIcons.sparkles;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Text(
                'Halo, ${authVm.currentUser?.fullName ?? 'Teman'}!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pilih kategori aktivitas utamamu agar StudyPlan menyesuaikan sapaan & pengalaman belajar. Semua fitur tetap gratis dan terbuka penuh!',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  itemCount: AppStrings.userCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final cat = AppStrings.userCategories[index];
                    final selected = _selected == cat;
                    return InkWell(
                      onTap: () => setState(() => _selected = cat),
                      borderRadius: BorderRadius.circular(18),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.lightGreen
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryGreen
                                : AppColors.cardBorderLight,
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: selected
                                  ? AppColors.primaryGreen
                                  : AppColors.cream,
                              child: Icon(
                                _iconFor(cat),
                                color: selected
                                    ? Colors.white
                                    : AppColors.primaryGreen,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                cat,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (selected)
                              const Icon(
                                LucideIcons.checkCircle2,
                                color: AppColors.primaryGreen,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              ElevatedButton(
                onPressed: () => authVm.completeCategorySelection(_selected),
                child: const Text('Mulai Gunakan StudyPlan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

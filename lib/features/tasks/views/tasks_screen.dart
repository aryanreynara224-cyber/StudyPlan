import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/task_item.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../notes/views/notes_screen.dart';
import '../viewmodels/tasks_viewmodel.dart';
import '../widgets/reward_reveal_dialog.dart';
import '../widgets/task_card.dart';
import 'task_form_sheet.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  Future<void> _toggleTask(BuildContext context, TaskItem task) async {
    final vm = context.read<TasksViewModel>();
    final drop = await vm.toggleTaskCompletion(task);
    if (drop != null && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (_) => RewardRevealDialog(reward: drop),
      );
    }
  }

  Future<void> _openForm(BuildContext context, {TaskItem? existing}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskFormSheet(existing: existing),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Tugas berhasil ditambahkan.'
                : 'Tugas berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TasksViewModel>();
    final tasks = vm.filteredTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const NotesScreen()),
              );
            },
            icon: const Icon(LucideIcons.fileText, size: 18),
            label: const Text('Catatan'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              onChanged: vm.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Cari tugas...',
                prefixIcon: Icon(LucideIcons.search, size: 18),
              ),
            ),
          ),
          // Status filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text('Aktif (${vm.pendingTasks.length})'),
                  selected: vm.filterMode == TaskFilterMode.pending,
                  onSelected: (_) => vm.setFilterMode(TaskFilterMode.pending),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Selesai (${vm.completedTasks.length})'),
                  selected: vm.filterMode == TaskFilterMode.completed,
                  onSelected: (_) => vm.setFilterMode(TaskFilterMode.completed),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Semua (${vm.allTasks.length})'),
                  selected: vm.filterMode == TaskFilterMode.all,
                  onSelected: (_) => vm.setFilterMode(TaskFilterMode.all),
                ),
                const SizedBox(width: 12),
                DropdownButton<String?>(
                  value: vm.categoryFilter,
                  underline: const SizedBox.shrink(),
                  hint: const Text('Semua Kategori'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Semua Kategori'),
                    ),
                    ...AppStrings.taskCategories.map(
                      (c) => DropdownMenuItem<String?>(
                        value: c,
                        child: Text(c),
                      ),
                    ),
                  ],
                  onChanged: vm.setCategoryFilter,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: EmptyStateCard(
                        icon: LucideIcons.checkSquare,
                        title: vm.allTasks.isEmpty
                            ? 'Belum Ada Tugas'
                            : 'Tidak Ada Tugas yang Cocok',
                        message: vm.allTasks.isEmpty
                            ? 'Tambahkan tugas belajarmu dan selesaikan untuk meraih XP serta hadiah kebun virtual!'
                            : 'Coba ubah kata kunci pencarian atau filter kategori.',
                        actionLabel:
                            vm.allTasks.isEmpty ? 'Tambah Tugas' : null,
                        onAction: vm.allTasks.isEmpty
                            ? () => _openForm(context)
                            : null,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return TaskCard(
                        task: task,
                        onToggleComplete: () => _toggleTask(context, task),
                        onToggleStep: (stepId) =>
                            vm.toggleChecklistStep(task, stepId),
                        onEdit: () => _openForm(context, existing: task),
                        onDelete: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Hapus Tugas'),
                              content: Text('Hapus tugas "${task.title}"?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Batal'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text(
                                    'Hapus',
                                    style: TextStyle(color: AppColors.danger),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (ok == true) {
                            await vm.deleteTask(task.id);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(LucideIcons.plus),
      ),
    );
  }
}

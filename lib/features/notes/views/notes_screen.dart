import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/study_note.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../viewmodels/notes_viewmodel.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  void _openEditor(BuildContext context, {StudyNote? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteEditorScreen(existing: existing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotesViewModel>();
    final notes = vm.filteredNotes;

    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Materi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              onChanged: vm.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Cari catatan...',
                prefixIcon: Icon(LucideIcons.search, size: 18),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: vm.categoryFilter == null,
                  onSelected: (_) => vm.setCategoryFilter(null),
                ),
                const SizedBox(width: 8),
                ...AppStrings.noteCategories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: vm.categoryFilter == cat,
                      onSelected: (_) => vm.setCategoryFilter(cat),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: EmptyStateCard(
                        icon: LucideIcons.fileText,
                        title: 'Belum Ada Catatan',
                        message:
                            'Tulis ringkasan kuliah, rumus, atau catatan belajar. Tersedia offline dan otomatis sinkron saat online.',
                        actionLabel: 'Buat Catatan',
                        onAction: () => _openEditor(context),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 86),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return NoteCard(
                        note: note,
                        onTap: () => _openEditor(context, existing: note),
                        onDelete: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Hapus Catatan'),
                              content: Text('Hapus catatan "${note.title}"?'),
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
                            await vm.deleteNote(note.id);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(context),
        child: const Icon(LucideIcons.plus),
      ),
    );
  }
}

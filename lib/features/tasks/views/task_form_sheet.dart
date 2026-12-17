import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/task_item.dart';
import '../../authentication/viewmodels/auth_viewmodel.dart';
import '../viewmodels/tasks_viewmodel.dart';

class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({super.key, this.existing});

  final TaskItem? existing;

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  final _stepCtrl = TextEditingController();

  late DateTime _deadline;
  late TaskPriority _priority;
  late String _category;
  late List<TaskChecklistStep> _checklist;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _deadline = e?.deadline ?? DateTime.now().add(const Duration(days: 1));
    _priority = e?.priority ?? TaskPriority.medium;
    _category = e?.category ?? AppStrings.taskCategories.first;
    _checklist = List<TaskChecklistStep>.from(e?.checklist ?? []);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _stepCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (!mounted) return;
    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _deadline.hour,
        time?.minute ?? _deadline.minute,
      );
    });
  }

  void _addStep() {
    final text = _stepCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _checklist.add(TaskChecklistStep(id: _uuid.v4(), title: text));
      _stepCtrl.clear();
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _errorMessage = 'Periksa kembali kolom wajib yang belum diisi.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final fallbackUid = context.read<AuthViewModel>().currentUid;
      await context.read<TasksViewModel>().saveTask(
            id: widget.existing?.id,
            fallbackUid: fallbackUid,
            title: _titleCtrl.text,
            description: _descCtrl.text,
            deadline: _deadline,
            priority: _priority,
            category: _category,
            checklist: _checklist,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null ? 'Tambah Tugas' : 'Edit Tugas',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleCtrl,
                validator: (v) =>
                    Validators.validateRequired(v, 'Judul tugas'),
                decoration: const InputDecoration(labelText: 'Judul Tugas'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi / Catatan (Opsional)',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDeadline,
                icon: const Icon(LucideIcons.calendarClock, size: 18),
                label: Text(
                  'Deadline: ${DateTimeUtils.formatDayDate(_deadline)} '
                  '${_deadline.hour.toString().padLeft(2, '0')}:'
                  '${_deadline.minute.toString().padLeft(2, '0')}',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: AppStrings.taskCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 12),
              const Text(
                'Prioritas',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: TaskPriority.values.map((p) {
                  final label = switch (p) {
                    TaskPriority.low => 'Rendah',
                    TaskPriority.medium => 'Sedang',
                    TaskPriority.high => 'Tinggi',
                    TaskPriority.urgent => 'Mendesak',
                  };
                  return ChoiceChip(
                    label: Text(label),
                    selected: _priority == p,
                    onSelected: (_) => setState(() => _priority = p),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const Text(
                'Checklist Sub-tugas',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _stepCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Tambah langkah...',
                      ),
                      onSubmitted: (_) => _addStep(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _addStep,
                    icon: const Icon(LucideIcons.plus),
                  ),
                ],
              ),
              if (_checklist.isNotEmpty) ...[
                const SizedBox(height: 8),
                ..._checklist.map(
                  (step) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(step.title),
                    trailing: IconButton(
                      icon: const Icon(LucideIcons.x, size: 16),
                      onPressed: () {
                        setState(() {
                          _checklist.removeWhere((s) => s.id == step.id);
                        });
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Simpan Tugas'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

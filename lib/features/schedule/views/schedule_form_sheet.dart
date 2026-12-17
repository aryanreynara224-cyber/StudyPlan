import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/schedule_item.dart';
import '../../authentication/viewmodels/auth_viewmodel.dart';
import '../viewmodels/schedule_viewmodel.dart';

class ScheduleFormSheet extends StatefulWidget {
  const ScheduleFormSheet({super.key, this.existing, this.initialWeekday});

  final ScheduleItem? existing;
  final int? initialWeekday;

  @override
  State<ScheduleFormSheet> createState() => _ScheduleFormSheetState();
}

class _ScheduleFormSheetState extends State<ScheduleFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _subjectCtrl;
  late final TextEditingController _instructorCtrl;
  late final TextEditingController _roomCtrl;

  late int _weekday;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late String _category;
  late int _colorHex;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _subjectCtrl = TextEditingController(text: e?.subjectName ?? '');
    _instructorCtrl = TextEditingController(text: e?.instructorName ?? '');
    _roomCtrl = TextEditingController(text: e?.room ?? '');
    _weekday = e?.weekday ?? widget.initialWeekday ?? DateTime.now().weekday;
    final startMin = e?.startMinutes ?? 8 * 60;
    final endMin = e?.endMinutes ?? 9 * 60 + 30;
    _start = TimeOfDay(hour: startMin ~/ 60, minute: startMin % 60);
    _end = TimeOfDay(hour: endMin ~/ 60, minute: endMin % 60);
    _category = e?.category ?? AppStrings.scheduleCategories.first;
    _colorHex = e?.colorHex ?? AppColors.schedulePalette.first.toARGB32();
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _instructorCtrl.dispose();
    _roomCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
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

    final startMin = _start.hour * 60 + _start.minute;
    final endMin = _end.hour * 60 + _end.minute;
    if (endMin <= startMin) {
      setState(() {
        _errorMessage = 'Jam selesai harus lebih besar dari jam mulai.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final fallbackUid = context.read<AuthViewModel>().currentUid;
      await context.read<ScheduleViewModel>().saveSchedule(
            id: widget.existing?.id,
            fallbackUid: fallbackUid,
            subjectName: _subjectCtrl.text,
            instructorName: _instructorCtrl.text,
            room: _roomCtrl.text,
            weekday: _weekday,
            startMinutes: startMin,
            endMinutes: endMin,
            category: _category,
            colorHex: _colorHex,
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
                widget.existing == null ? 'Tambah Jadwal' : 'Edit Jadwal',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _subjectCtrl,
                validator: (v) =>
                    Validators.validateRequired(v, 'Mata pelajaran / kuliah'),
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah / Pelajaran',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _instructorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Dosen / Pengajar (Opsional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _roomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Ruangan / Link (Opsional)',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _weekday,
                decoration: const InputDecoration(labelText: 'Hari'),
                items: List.generate(
                  7,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text(DateTimeUtils.weekdayLabel(i + 1)),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) setState(() => _weekday = v);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickTime(isStart: true),
                      child: Text('Mulai: ${_start.format(context)}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickTime(isStart: false),
                      child: Text('Selesai: ${_end.format(context)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: AppStrings.scheduleCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Warna Kartu Jadwal',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: AppColors.schedulePalette.map((color) {
                  final val = color.toARGB32();
                  final selected = _colorHex == val;
                  return GestureDetector(
                    onTap: () => setState(() => _colorHex = val),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                                color: Theme.of(context).colorScheme.onSurface,
                                width: 3,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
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
                    : const Text('Simpan Jadwal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

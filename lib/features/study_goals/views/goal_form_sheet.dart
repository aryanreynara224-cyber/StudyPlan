import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/study_goal.dart';
import '../viewmodels/study_goals_viewmodel.dart';

class GoalFormSheet extends StatefulWidget {
  const GoalFormSheet({super.key, this.existing});

  final StudyGoal? existing;

  @override
  State<GoalFormSheet> createState() => _GoalFormSheetState();
}

class _GoalFormSheetState extends State<GoalFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subjectCtrl;
  late int _targetMinutes;
  late bool _isWeekly;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _subjectCtrl = TextEditingController(text: e?.subject ?? '');
    _targetMinutes = e?.targetMinutes ?? 60;
    _isWeekly = e?.isWeekly ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<StudyGoalsViewModel>().saveGoal(
          id: widget.existing?.id,
          title: _titleCtrl.text,
          subject: _subjectCtrl.text,
          targetMinutes: _targetMinutes,
          isWeekly: _isWeekly,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null
                  ? 'Tambah Target Belajar'
                  : 'Edit Target Belajar',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleCtrl,
              validator: (v) =>
                  Validators.validateRequired(v, 'Judul target'),
              decoration: const InputDecoration(labelText: 'Nama Target'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _subjectCtrl,
              validator: (v) =>
                  Validators.validateRequired(v, 'Topik / Mata Kuliah'),
              decoration: const InputDecoration(labelText: 'Topik / Mata Kuliah'),
            ),
            const SizedBox(height: 12),
            Text(
              'Durasi Target: $_targetMinutes menit',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: _targetMinutes.toDouble(),
              min: 15,
              max: 600,
              divisions: 39,
              label: '$_targetMinutes mnt',
              onChanged: (v) => setState(() => _targetMinutes = v.round()),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Target Mingguan (off = Target Harian)'),
              value: _isWeekly,
              onChanged: (v) => setState(() => _isWeekly = v),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Simpan Target'),
            ),
          ],
        ),
      ),
    );
  }
}

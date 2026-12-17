import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/academic_event.dart';
import '../viewmodels/calendar_viewmodel.dart';

class EventFormSheet extends StatefulWidget {
  const EventFormSheet({super.key, this.existing, required this.initialDate});

  final AcademicEvent? existing;
  final DateTime initialDate;

  @override
  State<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<EventFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late DateTime _dateTime;
  late AcademicEventType _type;
  late int _colorHex;
  late bool _isImportant;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _dateTime = e?.dateTime ?? widget.initialDate;
    _type = e?.eventType ?? AcademicEventType.academic;
    _colorHex = e?.colorHex ?? AppColors.primaryGreen.toARGB32();
    _isImportant = e?.isImportant ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<CalendarViewModel>().saveEvent(
          id: widget.existing?.id,
          title: _titleCtrl.text,
          description: _descCtrl.text,
          dateTime: _dateTime,
          eventType: _type,
          colorHex: _colorHex,
          isImportant: _isImportant,
        );
    if (mounted) Navigator.of(context).pop();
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
                widget.existing == null
                    ? 'Tambah Acara Kalender'
                    : 'Edit Acara',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleCtrl,
                validator: (v) =>
                    Validators.validateRequired(v, 'Judul acara'),
                decoration: const InputDecoration(labelText: 'Judul Acara'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dateTime,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    setState(() {
                      _dateTime = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                        _dateTime.hour,
                        _dateTime.minute,
                      );
                    });
                  }
                },
                child: Text('Tanggal: ${DateTimeUtils.formatDayDate(_dateTime)}'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AcademicEventType>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Jenis Acara'),
                items: AcademicEventType.values.map((t) {
                  final label = switch (t) {
                    AcademicEventType.exam => 'Ujian / Evaluasi',
                    AcademicEventType.academic => 'Acara Akademik',
                    AcademicEventType.personal => 'Kegiatan Pribadi',
                    AcademicEventType.seminar => 'Seminar / Workshop',
                  };
                  return DropdownMenuItem(value: t, child: Text(label));
                }).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tandai sebagai tanggal penting'),
                value: _isImportant,
                onChanged: (v) => setState(() => _isImportant = v),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Simpan Acara'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

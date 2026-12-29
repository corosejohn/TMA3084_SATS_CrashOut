import 'package:flutter/material.dart';
import 'package:sats_app/core/theme/app_theme.dart';
import 'package:sats_app/core/widget/sats_inline_calendar.dart';
import 'package:sats_app/features/deadlines/models/deadline_model.dart';

class SetDeadlineScreen extends StatefulWidget {
  final SatsDeadlineItem? existingItem;

  const SetDeadlineScreen({super.key, this.existingItem});

  @override
  State<SetDeadlineScreen> createState() => _SetDeadlineScreenState();
}

class _SetDeadlineScreenState extends State<SetDeadlineScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _programmeController;
  late final TextEditingController _responsibleController;

  String _documentType = 'Treasury Form';
  DeadlineType _type = DeadlineType.submission;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 17, minute: 0);
  String _reminderOffset = '1 Day';

  final List<String> _docTypes = const [
    'Treasury Form',
    'Proposal Paperwork',
    'Official Memo',
  ];

  final List<String> _reminders = const [
    'None',
    '1 Day',
    '3 Days',
    '1 week',
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _programmeController = TextEditingController(
      text: existing?.programme ?? 'Sakura Showcase 2026',
    );
    _responsibleController = TextEditingController(
      text: existing?.responsible ?? 'Setiausaha Program',
    );

    if (existing != null) {
      _documentType = existing.documentType;
      _type = existing.type;
      _selectedDate = DateTime(
        existing.dueDateTime.year,
        existing.dueDateTime.month,
        existing.dueDateTime.day,
      );
      _selectedTime = TimeOfDay(
        hour: existing.dueDateTime.hour,
        minute: existing.dueDateTime.minute,
      );
      _reminderOffset = existing.reminderOffset;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _programmeController.dispose();
    _responsibleController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final due = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final existing = widget.existingItem;
    final result = SatsDeadlineItem(
      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      programme: _programmeController.text.trim(),
      documentType: _documentType,
      responsible: _responsibleController.text.trim(),
      type: _type,
      dueDateTime: due,
      reminderOffset: _reminderOffset,
      isCompleted: existing?.isCompleted ?? false,
      isNudged: existing?.isNudged ?? false,
      isEscalated: existing?.isEscalated ?? false,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingItem != null;

    return Scaffold(
      appBar: SatsModuleAppBar(
        title: isEditing ? 'Extend Deadline' : 'Set Deadline',
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _programmeController,
              decoration: const InputDecoration(labelText: 'Programme'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a programme' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _responsibleController,
              decoration: const InputDecoration(labelText: 'Responsible'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter responsible person'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _documentType,
              decoration: const InputDecoration(labelText: 'Document Type'),
              items: _docTypes
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _documentType = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DeadlineType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Deadline Type'),
              items: const [
                DropdownMenuItem(
                  value: DeadlineType.submission,
                  child: Text('Submission'),
                ),
                DropdownMenuItem(
                  value: DeadlineType.review,
                  child: Text('Review'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _type = v);
              },
            ),
            const SizedBox(height: 16),
            SatsInlineCalendar(
              selectedDate: _selectedDate,
              onDateSelected: (d) => setState(() => _selectedDate = d),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Due Time'),
              subtitle: Text(_selectedTime.format(context)),
              trailing: const Icon(Icons.access_time),
              onTap: _pickTime,
            ),
            DropdownButtonFormField<String>(
              initialValue: _reminderOffset,
              decoration: const InputDecoration(labelText: 'Reminder'),
              items: _reminders
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _reminderOffset = v);
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: SatsColors.primaryAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _save,
              child: Text(isEditing ? 'Save New Deadline' : 'Create Deadline'),
            ),
          ],
        ),
      ),
    );
  }
}
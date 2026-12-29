import 'package:flutter/material.dart';
import 'package:sats_app/core/theme/app_theme.dart';
import 'package:sats_app/core/widget/sats_inline_calendar.dart';
import 'package:sats_app/features/deadlines/models/deadline_model.dart';

/// FR-06-01: Set Deadline / Extend Deadline Screen
class SetDeadlineScreen extends StatefulWidget {
  final SatsDeadlineItem? existingItem;

  const SetDeadlineScreen({super.key, this.existingItem});

  @override
  State<SetDeadlineScreen> createState() => _SetDeadlineScreenState();
}

class _SetDeadlineScreenState extends State<SetDeadlineScreen> {
  final List<String> _programmes = const [
    'Sakura Show Case 2026',
    'Sakura Kenyalang 2026',
    'AGM JPK Sakura',
    'Anggaran Majlis Makan Malam',
  ];

  final List<String> _hours = const [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    '11',
    '12',
  ];

  final List<String> _minutes = const ['00', '15', '29', '30', '45', '59'];
  final List<String> _periods = const ['AM', 'PM'];
  final List<String> _reminderOptions = const [
    'None',
    '1 Day',
    '3 Days',
    '1 week',
  ];

  late String _selectedProgramme;
  late DeadlineType _selectedType;
  late DateTime _selectedDate;
  late String _selectedHour;
  late String _selectedMinute;
  late String _selectedPeriod;
  late String _selectedReminder;

  bool get _isExtending => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    if (existing != null) {
      _selectedProgramme = _programmes.contains(existing.programme)
          ? existing.programme
          : _programmes.first;
      _selectedType = existing.type;

      final baseDate = existing.dueDateTime.isBefore(DateTime.now())
          ? DateTime.now().add(const Duration(days: 7))
          : existing.dueDateTime;
      _selectedDate = DateTime(baseDate.year, baseDate.month, baseDate.day);

      final h = existing.dueDateTime.hour;
      final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
      _selectedHour = '$h12';
      final minStr = existing.dueDateTime.minute.toString().padLeft(2, '0');
      _selectedMinute = _minutes.contains(minStr) ? minStr : '59';
      _selectedPeriod = h >= 12 ? 'PM' : 'AM';
      _selectedReminder = _reminderOptions.contains(existing.reminderOffset)
          ? existing.reminderOffset
          : '1 Day';
    } else {
      final defaultFuture = DateTime.now().add(const Duration(days: 13));
      _selectedProgramme = _programmes.first;
      _selectedType = DeadlineType.submission;
      _selectedDate = DateTime(
        defaultFuture.year,
        defaultFuture.month,
        defaultFuture.day,
      );
      _selectedHour = '11';
      _selectedMinute = '59';
      _selectedPeriod = 'PM';
      _selectedReminder = '1 Day';
    }
  }

  DateTime _buildFinalDateTime() {
    int hour24 = int.parse(_selectedHour);
    if (_selectedPeriod == 'PM' && hour24 != 12) {
      hour24 += 12;
    } else if (_selectedPeriod == 'AM' && hour24 == 12) {
      hour24 = 0;
    }
    final minute = int.parse(_selectedMinute);
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      hour24,
      minute,
    );
  }

  String _inferDocumentType(String programme) {
    if (programme.toLowerCase().contains('anggaran')) {
      return 'Treasury Form';
    }
    if (programme.toLowerCase().contains('agm')) {
      return 'Official Memo';
    }
    return 'Proposal Paperwork';
  }

  void _submitDeadline() {
    final finalDateTime = _buildFinalDateTime();

    if (_isExtending) {
      final updated = widget.existingItem!.copyWith(
        programme: _selectedProgramme,
        type: _selectedType,
        dueDateTime: finalDateTime,
        reminderOffset: _selectedReminder,
        isCompleted: false,
      );
      Navigator.pop(context, updated);
      return;
    }

    final docType = _inferDocumentType(_selectedProgramme);
    final created = SatsDeadlineItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _selectedProgramme,
      programme: _selectedProgramme,
      documentType: docType,
      responsible: _selectedType == DeadlineType.submission
          ? 'Setiausaha Program'
          : 'Bendahari JPK',
      type: _selectedType,
      dueDateTime: finalDateTime,
      reminderOffset: _selectedReminder,
    );

    Navigator.pop(context, created);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SatsModuleAppBar(
        title: _isExtending ? 'Extend Deadline' : 'Set Deadline',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionLabel(text: 'PROGRAMME'),
          const SizedBox(height: 8),
          _StyledDropdown<String>(
            value: _selectedProgramme,
            items: _programmes,
            labelBuilder: (v) => v,
            onChanged: (val) {
              if (val != null) setState(() => _selectedProgramme = val);
            },
          ),
          const SizedBox(height: 14),

          // DEADLINE TYPE Pill Switch: Submission | Review
          const _SectionLabel(text: 'DEADLINE TYPE'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F6),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                _TypePillOption(
                  label: 'Submission',
                  selected: _selectedType == DeadlineType.submission,
                  onTap: () =>
                      setState(() => _selectedType = DeadlineType.submission),
                ),
                _TypePillOption(
                  label: 'Review',
                  selected: _selectedType == DeadlineType.review,
                  onTap: () =>
                      setState(() => _selectedType = DeadlineType.review),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Shared Calendar with Month & Year Selectors
          SatsInlineCalendar(
            selectedDate: _selectedDate,
            onDateSelected: (picked) {
              setState(() => _selectedDate = picked);
            },
          ),
          const SizedBox(height: 14),

          // TIME: Three-Box Selector (11 | 59 | PM)
          const _SectionLabel(text: 'TIME'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StyledDropdown<String>(
                  value: _selectedHour,
                  items: _hours,
                  labelBuilder: (v) => v,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedHour = val);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StyledDropdown<String>(
                  value: _selectedMinute,
                  items: _minutes,
                  labelBuilder: (v) => v,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedMinute = val);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StyledDropdown<String>(
                  value: _selectedPeriod,
                  items: _periods,
                  labelBuilder: (v) => v,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedPeriod = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // REMINDER Chips: None | 1 Day | 3 Days | 1 week
          const _SectionLabel(text: 'REMINDER'),
          const SizedBox(height: 8),
          Row(
            children: List.generate(_reminderOptions.length, (index) {
              final option = _reminderOptions[index];
              final selected = _selectedReminder == option;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == _reminderOptions.length - 1 ? 0 : 8,
                  ),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedReminder = option),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFFE0F7FA)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? SatsColors.primaryAccent
                              : SatsColors.borderGrey,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          option,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? SatsColors.primaryAccent
                                : SatsColors.darkInk,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 22),

          // Bottom Action Buttons: Cancel | SET
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SatsColors.primaryAccent,
                    side: const BorderSide(color: SatsColors.primaryAccent),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () => Navigator.maybePop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  key: const Key('confirm_set_deadline_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SatsColors.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _submitDeadline,
                  child: Text(
                    _isExtending ? 'UPDATE' : 'SET',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TypePillOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypePillOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? SatsColors.primaryAccent
                    : Colors.grey.shade600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StyledDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;

  const _StyledDropdown({
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SatsColors.borderGrey),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style: const TextStyle(
            fontSize: 13,
            color: SatsColors.darkInk,
            fontWeight: FontWeight.w500,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(labelBuilder(item)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.grey,
      ),
    );
  }
}


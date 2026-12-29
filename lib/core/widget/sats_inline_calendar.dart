import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sats_app/core/theme/app_theme.dart';

/// Shared Figma-matched inline calendar (Suâ€“Sa) with Month & Year selectors
/// used across FR-06 (Set Deadline) and FR-08 (Booking Appointment).
class SatsInlineCalendar extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final int minYear;
  final int maxYear;

  const SatsInlineCalendar({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.minYear = 2024,
    this.maxYear = 2032,
  });

  @override
  State<SatsInlineCalendar> createState() => _SatsInlineCalendarState();
}

class _SatsInlineCalendarState extends State<SatsInlineCalendar> {
  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _weekdayHeaders = [
    'Su',
    'Mo',
    'Tu',
    'We',
    'Th',
    'Fr',
    'Sa',
  ];

  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      1,
    );
  }

  @override
  void didUpdateWidget(covariant SatsInlineCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate.year != widget.selectedDate.year ||
        oldWidget.selectedDate.month != widget.selectedDate.month) {
      _displayedMonth = DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
        1,
      );
    }
  }

  void _changeMonthYear(int year, int month) {
    if (year < widget.minYear || year > widget.maxYear) return;

    final maxDaysInTargetMonth = DateTime(year, month + 1, 0).day;
    final clampedDay = math.min(widget.selectedDate.day, maxDaysInTargetMonth);
    final updatedSelection = DateTime(year, month, clampedDay);

    setState(() {
      _displayedMonth = DateTime(year, month, 1);
    });
    widget.onDateSelected(updatedSelection);
  }

  void _stepMonth(int delta) {
    final next = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + delta,
      1,
    );
    _changeMonthYear(next.year, next.month);
  }

  void _jumpToToday() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    setState(() {
      _displayedMonth = DateTime(today.year, today.month, 1);
    });
    widget.onDateSelected(today);
  }

  @override
  Widget build(BuildContext context) {
    final year = _displayedMonth.year;
    final month = _displayedMonth.month;

    final daysInMonth = DateTime(year, month + 1, 0).day;
    final prevMonthDays = DateTime(year, month, 0).day;
    final firstWeekdayOffset = DateTime(year, month, 1).weekday % 7;
    final totalCells = ((firstWeekdayOffset + daysInMonth + 6) ~/ 7) * 7;

    final canGoPrev = !(year == widget.minYear && month == 1);
    final canGoNext = !(year == widget.maxYear && month == 12);

    final years = List.generate(
      widget.maxYear - widget.minYear + 1,
      (i) => widget.minYear + i,
    );

    final now = DateTime.now();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SatsColors.borderGrey),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('calendar_prev_month_btn'),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.chevron_left,
                    size: 20,
                    color: canGoPrev
                        ? SatsColors.darkInk
                        : Colors.grey.shade300,
                  ),
                  onPressed: canGoPrev ? () => _stepMonth(-1) : null,
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _CompactPickerPill<int>(
                        key: const Key('calendar_month_dropdown'),
                        value: month,
                        items: List.generate(12, (i) => i + 1),
                        labelBuilder: (m) => _monthNames[m - 1],
                        onChanged: (newMonth) {
                          if (newMonth != null) {
                            _changeMonthYear(year, newMonth);
                          }
                        },
                      ),
                      const SizedBox(width: 6),
                      _CompactPickerPill<int>(
                        key: const Key('calendar_year_dropdown'),
                        value: years.contains(year) ? year : years.first,
                        items: years,
                        labelBuilder: (y) => '$y',
                        onChanged: (newYear) {
                          if (newYear != null) {
                            _changeMonthYear(newYear, month);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _jumpToToday,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F7FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: SatsColors.primaryAccent,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('calendar_next_month_btn'),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: canGoNext
                        ? SatsColors.darkInk
                        : Colors.grey.shade300,
                  ),
                  onPressed: canGoNext ? () => _stepMonth(1) : null,
                ),
              ],
            ),
          ),
          Row(
            children: _weekdayHeaders
                .map(
                  (h) => Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey.shade200),
                          bottom: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          h,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - firstWeekdayOffset + 1;
              final isCurrentMonth = dayNumber >= 1 && dayNumber <= daysInMonth;

              final displayDay = isCurrentMonth
                  ? dayNumber
                  : (dayNumber < 1
                        ? prevMonthDays + dayNumber
                        : dayNumber - daysInMonth);

              final isSelected =
                  isCurrentMonth &&
                  widget.selectedDate.year == year &&
                  widget.selectedDate.month == month &&
                  widget.selectedDate.day == dayNumber;

              final isToday =
                  isCurrentMonth &&
                  now.year == year &&
                  now.month == month &&
                  now.day == dayNumber;

              return GestureDetector(
                onTap: () {
                  if (isCurrentMonth) {
                    widget.onDateSelected(DateTime(year, month, dayNumber));
                  } else if (dayNumber < 1) {
                    final prevDate = DateTime(year, month - 1, displayDay);
                    setState(() {
                      _displayedMonth = DateTime(
                        prevDate.year,
                        prevDate.month,
                        1,
                      );
                    });
                    widget.onDateSelected(prevDate);
                  } else {
                    final nextDate = DateTime(year, month + 1, displayDay);
                    setState(() {
                      _displayedMonth = DateTime(
                        nextDate.year,
                        nextDate.month,
                        1,
                      );
                    });
                    widget.onDateSelected(nextDate);
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade200, width: 0.5),
                  ),
                  child: Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? SatsColors.primaryAccent
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: isToday && !isSelected
                            ? Border.all(
                                color: SatsColors.primaryAccent,
                                width: 1.2,
                              )
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '$displayDay',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected || isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : isCurrentMonth
                                ? SatsColors.darkInk
                                : Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CompactPickerPill<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;

  const _CompactPickerPill({
    super.key,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SatsColors.borderGrey),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: SatsColors.darkInk,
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


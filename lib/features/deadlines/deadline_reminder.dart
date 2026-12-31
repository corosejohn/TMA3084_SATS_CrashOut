///Annievya Chee 103392
/// FR-06 in-app reminder rule
const Map<String, Duration> reminderOffsets = {
  '1 Day': Duration(days: 1),
  '3 Days': Duration(days: 3),
  '1 week': Duration(days: 7),
};

/// True when the reminder time has been reached and the deadline has not passed.
bool isReminderDue({
  required DateTime due,
  required String reminderOffset,
  required bool isCompleted,
  required DateTime now,
}) {
  final offset = reminderOffsets[reminderOffset];
  if (offset == null || isCompleted || now.isAfter(due)) return false;
  return !now.isBefore(due.subtract(offset));
}git status --short
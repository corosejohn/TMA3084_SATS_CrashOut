enum DeadlineType { submission, review }

class SatsDeadlineItem {
  final String id;
  final String title;
  final String programme;
  final String documentType;
  final String responsible;
  final DeadlineType type;
  final DateTime dueDateTime;
  final String reminderOffset;
  final bool isCompleted;
  final bool isNudged;
  final bool isEscalated;

  const SatsDeadlineItem({
    required this.id,
    required this.title,
    required this.programme,
    required this.documentType,
    required this.responsible,
    required this.type,
    required this.dueDateTime,
    this.reminderOffset = '1 Day',
    this.isCompleted = false,
    this.isNudged = false,
    this.isEscalated = false,
  });

  bool get isOverdue => !isCompleted && dueDateTime.isBefore(DateTime.now());

  bool get isDueToday {
    if (isCompleted) return false;
    final now = DateTime.now();
    return dueDateTime.year == now.year &&
        dueDateTime.month == now.month &&
        dueDateTime.day == now.day;
  }

  int get daysOverdue {
    if (!isOverdue) return 0;
    final diff = DateTime.now().difference(dueDateTime).inDays;
    return diff < 1 ? 1 : diff;
  }

  int get daysRemaining {
    if (isOverdue || isCompleted) return 0;
    final diff = dueDateTime.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  String get formattedDate =>
      '${dueDateTime.day.toString().padLeft(2, '0')}/'
      '${dueDateTime.month.toString().padLeft(2, '0')}/'
      '${dueDateTime.year}';

  String get formattedDateTime {
    final hour12 = dueDateTime.hour == 0
        ? 12
        : (dueDateTime.hour > 12 ? dueDateTime.hour - 12 : dueDateTime.hour);
    final minute = dueDateTime.minute.toString().padLeft(2, '0');
    final period = dueDateTime.hour >= 12 ? 'PM' : 'AM';
    return '$formattedDate - $hour12.$minute $period';
  }

  String get reminderDisplayLabel {
    switch (reminderOffset) {
      case 'None':
        return 'None';
      case '1 Day':
        return '1 day before';
      case '3 Days':
        return '3 days before';
      case '1 week':
        return '1 week before';
      default:
        return reminderOffset;
    }
  }

  SatsDeadlineItem copyWith({
    String? id,
    String? title,
    String? programme,
    String? documentType,
    String? responsible,
    DeadlineType? type,
    DateTime? dueDateTime,
    String? reminderOffset,
    bool? isCompleted,
    bool? isNudged,
    bool? isEscalated,
  }) {
    return SatsDeadlineItem(
      id: id ?? this.id,
      title: title ?? this.title,
      programme: programme ?? this.programme,
      documentType: documentType ?? this.documentType,
      responsible: responsible ?? this.responsible,
      type: type ?? this.type,
      dueDateTime: dueDateTime ?? this.dueDateTime,
      reminderOffset: reminderOffset ?? this.reminderOffset,
      isCompleted: isCompleted ?? this.isCompleted,
      isNudged: isNudged ?? this.isNudged,
      isEscalated: isEscalated ?? this.isEscalated,
    );
  }
}

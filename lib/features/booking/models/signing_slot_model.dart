enum SignerRole { president, principal }

extension SignerRoleExtension on SignerRole {
  String get shortLabel {
    switch (this) {
      case SignerRole.president:
        return 'President';
      case SignerRole.principal:
        return 'Principal';
    }
  }

  String get organization {
    switch (this) {
      case SignerRole.president:
        return 'JPK Sakura';
      case SignerRole.principal:
        return 'College Sakura Office';
    }
  }

  String get location {
    switch (this) {
      case SignerRole.president:
        return 'Bilik Gerakan JPK Sakura';
      case SignerRole.principal:
        return 'College Sakura Office';
    }
  }
}

class SignOffDocument {
  final String noJilid;
  final String programme;
  final String status;

  const SignOffDocument({
    required this.noJilid,
    required this.programme,
    this.status = 'Approved',
  });

  String get dropdownLabel => '$noJilid — $programme';
}

class SigningAppointment {
  final String id;
  final SignerRole signer;
  final String purpose;
  final String programme;
  final String noJilid;
  final DateTime date;
  final String timeSlot;
  final String bookedBy;

  const SigningAppointment({
    required this.id,
    required this.signer,
    required this.purpose,
    required this.programme,
    required this.noJilid,
    required this.date,
    required this.timeSlot,
    this.bookedBy = 'Secretary',
  });

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String get fullFormattedDate {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return '$weekday, ${date.day} $month ${date.year}';
  }

  String get formattedTimeRange {
    switch (timeSlot) {
      case '9.00-10.00':
        return '9.00 - 10.00 AM';
      case '11.00-12.00':
        return '11.00 - 12.00 PM';
      case '13.00-14.00':
        return '1.00 - 2.00 PM';
      case '15.00-17.00':
        return '3.00 - 5.00 PM';
      default:
        return timeSlot;
    }
  }

  static bool isSameCalendarDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool hasSlotCollision({
    required List<SigningAppointment> existing,
    required SignerRole signer,
    required DateTime date,
    required String timeSlot,
  }) {
    return existing.any(
      (appt) =>
          appt.signer == signer &&
          isSameCalendarDay(appt.date, date) &&
          appt.timeSlot == timeSlot,
    );
  }
}

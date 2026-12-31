import 'package:flutter_test/flutter_test.dart';
import 'package:sats_app/features/deadlines/deadline_reminder.dart';

void main() {
  final due = DateTime(2027, 1, 10, 12);

  bool check(DateTime now, {String offset = '1 Day', bool done = false}) =>
      isReminderDue(
          due: due, reminderOffset: offset, isCompleted: done, now: now);

  test('not due before the reminder time', () {
    expect(check(DateTime(2027, 1, 9, 11)), isFalse);
  });

  test('due from the reminder time until the deadline', () {
    expect(check(DateTime(2027, 1, 9, 12)), isTrue);
    expect(check(DateTime(2027, 1, 10, 11)), isTrue);
  });

  test('not due after the deadline', () {
    expect(check(DateTime(2027, 1, 10, 13)), isFalse);
  });

  test('not due when completed or set to None', () {
    expect(check(DateTime(2027, 1, 10), done: true), isFalse);
    expect(check(DateTime(2027, 1, 10), offset: 'None'), isFalse);
  });
}
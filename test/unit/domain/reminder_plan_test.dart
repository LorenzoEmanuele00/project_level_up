import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/reminder_plan.dart';

import 'support/fixtures.dart';

/// Whether the machine zone changes its clock in spring 2026 (Europe/Rome:
/// run with `TZ=Europe/Rome`). The DST tests are skipped otherwise.
final _hasDst =
    DateTime(2026, 3, 30).difference(DateTime(2026, 3, 29)).inHours == 23;
const _needsDst = 'needs a zone with daylight saving: run TZ=Europe/Rome';

List<Reminder> _plan({
  List<Habit>? habits,
  List<Completion> completions = const [],
  DateTime? now,
}) => planReminders(
  habits: habits ?? [habitFixture()],
  completions: completions,
  now: now ?? DateTime(2026, 12, 17, 7),
);

Iterable<DateTime> _times(List<Reminder> plan) => plan.map((r) => r.at);

void main() {
  test('plans morning and evening of 28 days, in time order', () {
    final plan = _plan();

    expect(plan, hasLength(56));
    expect(plan.first.at, DateTime(2026, 12, 17, 8));
    expect(plan.first.slot, ReminderSlot.morning);
    expect(plan[1].at, DateTime(2026, 12, 17, 20));
    expect(plan[1].slot, ReminderSlot.evening);
    expect(plan.last.at, DateTime(2027, 1, 13, 20));
    expect(_times(plan), orderedEquals([..._times(plan)]..sort()));
  });

  test('plans nothing without habits', () {
    expect(_plan(habits: []), isEmpty);
  });

  test('plans nothing for archived habits only', () {
    expect(_plan(habits: [habitFixture(archived: true)]), isEmpty);
  });

  test('skips the times already past today', () {
    final plan = _plan(now: DateTime(2026, 12, 17, 12));

    expect(plan.first.at, DateTime(2026, 12, 17, 20));
    expect(plan, hasLength(55));
  });

  test('a time equal to now is not in the future', () {
    final plan = _plan(now: DateTime(2026, 12, 17, 8));

    expect(plan.first.at, DateTime(2026, 12, 17, 20));
  });

  test('a completed mission skips only today', () {
    final plan = _plan(
      completions: [completionFixture(DateTime(2026, 12, 17, 7))],
      now: DateTime(2026, 12, 17, 12),
    );

    expect(plan.first.at, DateTime(2026, 12, 18, 8));
    expect(plan, hasLength(54));
  });

  test('a habit still open today keeps the reminder', () {
    final plan = _plan(
      habits: [
        habitFixture(),
        habitFixture(id: 'habit-2'),
      ],
      completions: [completionFixture(DateTime(2026, 12, 17, 7))],
      now: DateTime(2026, 12, 17, 12),
    );

    expect(plan.first.at, DateTime(2026, 12, 17, 20));
  });

  test('a met weekly quota silences the rest of the week', () {
    final plan = _plan(
      habits: [habitFixture(frequency: Frequency.x3)],
      completions: [
        for (var day = 14; day <= 16; day++)
          completionFixture(
            DateTime(2026, 12, day, 9),
            frequency: Frequency.x3,
          ),
      ],
    );

    // Monday of the next week.
    expect(plan.first.at, DateTime(2026, 12, 21, 8));
  });

  test('a habit created in the future is not due before that day', () {
    final plan = _plan(
      habits: [habitFixture(createdAt: DateTime(2026, 12, 20, 9))],
    );

    expect(plan.first.at, DateTime(2026, 12, 20, 8));
  });

  test('ids are unique, fit in 32 bits and depend on day and slot only', () {
    final plan = _plan();
    final later = _plan(now: DateTime(2026, 12, 18, 7));

    expect(plan.map((r) => r.id).toSet(), hasLength(plan.length));
    expect(plan.every((r) => r.id >= 0 && r.id <= 0x7fffffff), isTrue);
    final byTime = {for (final r in plan) r.at: r.id};
    for (final reminder in later) {
      if (byTime.containsKey(reminder.at)) {
        expect(reminder.id, byTime[reminder.at]);
      }
    }
  });

  test('the settings compare by value', () {
    expect(const ReminderSettings(enabled: false), ReminderSettings.off);
    expect(
      const ReminderSettings(enabled: false).hashCode,
      ReminderSettings.off.hashCode,
    );
    expect(const ReminderSettings(enabled: true), isNot(ReminderSettings.off));
  });

  test('the day and slot, and so the time, come back from the id', () {
    for (final reminder in _plan()) {
      expect(reminderIdOf(reminder.at, reminder.slot), reminder.id);
      expect(reminderTimeOfId(reminder.id), reminder.at);
    }
  });

  test('reminders compare by value', () {
    expect(_plan(), _plan());
    expect(_plan().first.hashCode, _plan().first.hashCode);
  });

  test('keeps 08:00 and 20:00 across the daylight saving change', () {
    final plan = _plan(now: DateTime(2026, 10, 20, 7));

    expect(plan.map((r) => r.at.hour).toSet(), {8, 20});
    expect(plan, hasLength(56));
    expect(plan.map((r) => r.id).toSet(), hasLength(56));
    expect(
      DateTime(2026, 10, 25, 20).difference(DateTime(2026, 10, 24, 20)),
      isNot(const Duration(hours: 24)),
    );
  }, skip: _hasDst ? false : _needsDst);
}

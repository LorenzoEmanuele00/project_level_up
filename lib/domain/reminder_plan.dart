import 'package:levelup/domain/calendar.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/schedule.dart';

/// The two daily reminders, at fixed local times.
enum ReminderSlot {
  morning(8),
  evening(20);

  const ReminderSlot(this.hour);

  /// The local hour of the reminder.
  final int hour;
}

/// Days covered by a plan, today included. Two slots a day stay under the 64
/// pending notifications iOS keeps.
const reminderWindowDays = 28;

/// One reminder to show at [at] (local time).
class Reminder {
  const Reminder({required this.id, required this.at, required this.slot});

  /// Stable for the same day and slot, and within 32 bits.
  final int id;
  final DateTime at;
  final ReminderSlot slot;

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.id == id &&
      other.at == at &&
      other.slot == slot;

  @override
  int get hashCode => Object.hash(id, at, slot);
}

/// The reminders wanted as of [now], in time order.
///
/// A slot is planned if it is still in the future and some active habit is
/// due on its day and not done that day. [completions] must cover the window
/// of the current week, as in `summarizeToday`.
List<Reminder> planReminders({
  required List<Habit> habits,
  required Iterable<Completion> completions,
  required DateTime now,
}) {
  final today = localDay(now);
  final window = completions.toList(growable: false);
  bool isPending(DateTime day) =>
      habits.any((h) => isDueOn(h, day, window) && !isDoneOn(h, day, window));

  return List.unmodifiable([
    for (var offset = 0; offset < reminderWindowDays; offset++)
      if (addLocalDays(today, offset) case final day when isPending(day))
        for (final slot in ReminderSlot.values)
          if (_timeOf(day, slot) case final at when at.isAfter(now))
            Reminder(id: reminderIdOf(day, slot), at: at, slot: slot),
  ]);
}

/// The wall clock time of [slot] on [day], whatever the daylight saving.
DateTime _timeOf(DateTime day, ReminderSlot slot) =>
    DateTime(day.year, day.month, day.day, slot.hour);

/// The id of the reminder of [slot] on [day].
int reminderIdOf(DateTime day, ReminderSlot slot) =>
    localDaysBetween(DateTime(1970), day) * ReminderSlot.values.length +
    slot.index;

/// The local time of the reminder with [id], read back from its day and slot.
DateTime reminderTimeOfId(int id) => _timeOf(
  addLocalDays(DateTime(1970), id ~/ ReminderSlot.values.length),
  ReminderSlot.values[id % ReminderSlot.values.length],
);

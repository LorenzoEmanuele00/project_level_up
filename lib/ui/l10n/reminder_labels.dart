import 'package:intl/intl.dart';
import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// The words of the reminder of each slot.
/// The times of the daily reminders, as written under their switch.
String reminderTimes(String locale) => [
  for (final slot in ReminderSlot.values)
    DateFormat.Hm(locale).format(DateTime(2000, 1, 1, slot.hour)),
].join(', ');

extension ReminderSlotLabels on ReminderSlot {
  String title(AppLocalizations l10n) => switch (this) {
    ReminderSlot.morning => l10n.reminderMorningTitle,
    ReminderSlot.evening => l10n.reminderEveningTitle,
  };

  String body(AppLocalizations l10n) => switch (this) {
    ReminderSlot.morning => l10n.reminderMorningBody,
    ReminderSlot.evening => l10n.reminderEveningBody,
  };
}

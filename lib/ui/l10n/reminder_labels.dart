import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// The words of the reminder of each slot.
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

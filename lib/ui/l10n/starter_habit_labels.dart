import 'package:levelup/domain/starter_habits.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// Localized names of the starter habits. A created habit keeps the name in
/// the language of the moment.
extension StarterHabitLabel on StarterHabit {
  String label(AppLocalizations l10n) => switch (this) {
    StarterHabit.workout => l10n.starterHabitWorkout,
    StarterHabit.reading => l10n.starterHabitReading,
    StarterHabit.meditation => l10n.starterHabitMeditation,
    StarterHabit.creative => l10n.starterHabitCreative,
    StarterHabit.run => l10n.starterHabitRun,
    StarterHabit.water => l10n.starterHabitWater,
    StarterHabit.study => l10n.starterHabitStudy,
    StarterHabit.sleep => l10n.starterHabitSleep,
  };
}

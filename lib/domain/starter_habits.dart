import 'package:levelup/domain/enums.dart';

/// Habits created when the user picks none.
const _fallbackCount = 3;

/// The habits offered at registration, in catalogue order. Their names are
/// localized, so they live in the UI.
enum StarterHabit {
  workout('gym', Difficulty.hard, Frequency.x3, HabitHue.red),
  reading('book', Difficulty.easy, Frequency.daily, HabitHue.blue),
  meditation('yoga', Difficulty.easy, Frequency.daily, HabitHue.green),
  creative('paint', Difficulty.medium, Frequency.x3, HabitHue.gold),
  run('run', Difficulty.medium, Frequency.x3, HabitHue.red),
  water('water', Difficulty.easy, Frequency.daily, HabitHue.blue),
  study('pencil', Difficulty.medium, Frequency.x5, HabitHue.teal),
  sleep('sleep', Difficulty.easy, Frequency.daily, HabitHue.teal);

  const StarterHabit(this.icon, this.difficulty, this.frequency, this.hue);

  /// Icon key.
  final String icon;
  final Difficulty difficulty;
  final Frequency frequency;
  final HabitHue hue;
}

/// The habits to create for the [selected] ones: in catalogue order, or the
/// first three of the catalogue when nothing is selected.
List<StarterHabit> habitsToCreate(Set<StarterHabit> selected) =>
    List.unmodifiable(
      selected.isEmpty
          ? StarterHabit.values.take(_fallbackCount)
          : StarterHabit.values.where(selected.contains),
    );

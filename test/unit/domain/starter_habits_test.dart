import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/starter_habits.dart';
import 'package:levelup/theme/icons.dart';

void main() {
  test('the catalogue has the eight habits in order', () {
    expect(
      [
        for (final h in StarterHabit.values)
          (h.name, h.difficulty, h.frequency, h.icon, h.hue),
      ],
      [
        ('workout', Difficulty.hard, Frequency.x3, 'gym', HabitHue.red),
        ('reading', Difficulty.easy, Frequency.daily, 'book', HabitHue.blue),
        (
          'meditation',
          Difficulty.easy,
          Frequency.daily,
          'yoga',
          HabitHue.green,
        ),
        ('creative', Difficulty.medium, Frequency.x3, 'paint', HabitHue.gold),
        ('run', Difficulty.medium, Frequency.x3, 'run', HabitHue.red),
        ('water', Difficulty.easy, Frequency.daily, 'water', HabitHue.blue),
        ('study', Difficulty.medium, Frequency.x5, 'pencil', HabitHue.teal),
        ('sleep', Difficulty.easy, Frequency.daily, 'sleep', HabitHue.teal),
      ],
    );
  });

  test('every icon exists', () {
    for (final habit in StarterHabit.values) {
      expect(AppIcons.isKnown(habit.icon), isTrue, reason: habit.name);
    }
  });

  group('habitsToCreate', () {
    test('is the first three when none is selected', () {
      expect(habitsToCreate({}), [
        StarterHabit.workout,
        StarterHabit.reading,
        StarterHabit.meditation,
      ]);
    });

    test('is the selection in catalogue order', () {
      expect(habitsToCreate({StarterHabit.sleep, StarterHabit.run}), [
        StarterHabit.run,
        StarterHabit.sleep,
      ]);
    });

    test('can be a single habit or all of them', () {
      expect(habitsToCreate({StarterHabit.water}), [StarterHabit.water]);
      expect(habitsToCreate(StarterHabit.values.toSet()), StarterHabit.values);
    });
  });
}

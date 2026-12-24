import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/class_presets.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/starter_habits.dart';

void main() {
  test('each class has its icon, accent and habits', () {
    expect(
      {
        for (final c in HeroClass.values)
          c: [
            presetOf(c).icon,
            presetOf(c).accent,
            presetOf(c).habits.toList(),
          ],
      },
      {
        HeroClass.warrior: [
          'gym',
          AccentKey.terracotta,
          [StarterHabit.workout, StarterHabit.run],
        ],
        HeroClass.scholar: [
          'book',
          AccentKey.slate,
          [StarterHabit.reading, StarterHabit.study],
        ],
        HeroClass.monk: [
          'yoga',
          AccentKey.sage,
          [StarterHabit.meditation, StarterHabit.sleep],
        ],
        HeroClass.creator: [
          'paint',
          AccentKey.rose,
          [StarterHabit.creative, StarterHabit.study],
        ],
        HeroClass.explorer: [
          'run',
          AccentKey.amber,
          [StarterHabit.run, StarterHabit.water],
        ],
      },
    );
  });
}

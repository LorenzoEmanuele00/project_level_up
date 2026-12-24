import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/starter_habits.dart';

/// What choosing a class suggests at registration.
typedef ClassPreset = ({
  String icon,
  AccentKey accent,
  Set<StarterHabit> habits,
});

ClassPreset presetOf(HeroClass heroClass) => switch (heroClass) {
  HeroClass.warrior => (
    icon: 'gym',
    accent: AccentKey.terracotta,
    habits: const {StarterHabit.workout, StarterHabit.run},
  ),
  HeroClass.scholar => (
    icon: 'book',
    accent: AccentKey.slate,
    habits: const {StarterHabit.reading, StarterHabit.study},
  ),
  HeroClass.monk => (
    icon: 'yoga',
    accent: AccentKey.sage,
    habits: const {StarterHabit.meditation, StarterHabit.sleep},
  ),
  HeroClass.creator => (
    icon: 'paint',
    accent: AccentKey.rose,
    habits: const {StarterHabit.creative, StarterHabit.study},
  ),
  HeroClass.explorer => (
    icon: 'run',
    accent: AccentKey.amber,
    habits: const {StarterHabit.run, StarterHabit.water},
  ),
};

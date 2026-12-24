import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';

import 'fixtures.dart';

/// Thursday 17 December 2026; the week goes from Monday 14 to Sunday 20.
final missionToday = DateTime(2026, 12, 17);

final _created = DateTime(2026, 12, 1);

/// A: daily, 20 EXP. B: x3, 40 EXP. C: x2, 10 EXP, archived. D: daily,
/// 10 EXP, created on Wednesday 16.
final missionHabits = <Habit>[
  habitFixture(id: 'a', createdAt: _created, bestStreak: 4),
  habitFixture(
    id: 'b',
    frequency: Frequency.x3,
    difficulty: Difficulty.hard,
    createdAt: _created,
    bestStreak: 2,
  ),
  habitFixture(
    id: 'c',
    frequency: Frequency.x2,
    difficulty: Difficulty.easy,
    archived: true,
    createdAt: _created,
    bestStreak: 9,
  ),
  habitFixture(
    id: 'd',
    difficulty: Difficulty.easy,
    createdAt: DateTime(2026, 12, 16, 8),
    bestStreak: 1,
  ),
];

Completion _done(String habitId, int day, int exp) =>
    completionFixture(DateTime(2026, 12, day, 10), habitId: habitId, exp: exp);

final missionCompletions = <Completion>[
  _done('a', 10, 20),
  _done('a', 11, 20),
  _done('a', 14, 20),
  _done('a', 15, 20),
  _done('a', 17, 20),
  _done('b', 14, 40),
  _done('b', 16, 40),
  _done('c', 15, 10),
  _done('d', 16, 10),
];

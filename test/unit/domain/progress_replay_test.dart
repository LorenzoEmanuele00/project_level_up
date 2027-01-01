import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/calendar.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/game_rules.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/progress_replay.dart';
import 'package:levelup/domain/results.dart';

import 'support/fixtures.dart';

Completion _done(DateTime at, {int exp = 10, String habitId = 'habit'}) =>
    Completion(
      id: '$habitId-${at.toIso8601String()}',
      habitId: habitId,
      at: at,
      exp: exp,
      frequency: Frequency.daily,
    );

Redemption _spent(DateTime at, int cost, {int levelAt = 1, String? rewardId}) =>
    Redemption(
      id: 'r-${at.toIso8601String()}',
      rewardName: 'Pizza',
      cost: cost,
      levelAt: levelAt,
      at: at,
      rewardId: rewardId,
    );

DateTime _day(int day, [int hour = 9]) => DateTime(2026, 3, day, hour);

void main() {
  group('replayHeroProgress', () {
    test('an empty history is a new hero', () {
      final progress = replayHeroProgress(completions: [], redemptions: []);

      expect((progress.level, progress.exp, progress.rewardPoints), (1, 0, 0));
    });

    test('adds up the EXP of two devices', () {
      final progress = replayHeroProgress(
        completions: [
          _done(_day(2), exp: 30),
          _done(_day(2, 10), exp: 10, habitId: 'other'),
        ],
        redemptions: [],
      );

      expect(progress.exp, 40);
    });

    test('pays the points of every level and takes the redemptions', () {
      final progress = replayHeroProgress(
        completions: [for (var d = 1; d <= 25; d++) _done(_day(d), exp: 10)],
        redemptions: [_spent(_day(26), 5)],
      );

      expect((progress.level, progress.exp, progress.rewardPoints), (3, 50, 5));
    });

    test('points spent twice end at zero, with no debt to pay back', () {
      final firstLevel = [for (var d = 1; d <= 10; d++) _done(_day(d))];
      final bothSpent = [_spent(_day(11), 5), _spent(_day(11, 10), 5)];

      final after = replayHeroProgress(
        completions: firstLevel,
        redemptions: bothSpent,
      );
      final nextLevel = replayHeroProgress(
        completions: [
          ...firstLevel,
          for (var d = 12; d <= 21; d++) _done(_day(d)),
        ],
        redemptions: bothSpent,
      );

      expect(after.rewardPoints, 0);
      expect(nextLevel.rewardPoints, 5);
    });

    test('counts once a habit done on two devices the same day', () {
      final progress = replayHeroProgress(
        completions: [_done(_day(2)), _done(_day(2, 20))],
        redemptions: [],
      );

      expect(progress.exp, 10);
    });

    test('charges once a reward redeemed on two devices', () {
      final progress = replayHeroProgress(
        completions: [for (var d = 1; d <= 20; d++) _done(_day(d))],
        redemptions: [
          _spent(_day(21), 5, rewardId: 'pizza'),
          _spent(_day(21, 10), 5, rewardId: 'pizza'),
        ],
      );

      expect(progress.rewardPoints, 5);
    });

    test('a clock moved back does not give spent points back', () {
      final progress = replayHeroProgress(
        completions: [for (var d = 1; d <= 10; d++) _done(_day(d))],
        redemptions: [_spent(_day(5, 12), 5, levelAt: 2)],
      );

      expect(progress.rewardPoints, 0);
    });

    test('still charges a redemption whose level is never reached again', () {
      final progress = replayHeroProgress(
        completions: [for (var d = 1; d <= 20; d++) _done(_day(d))],
        redemptions: [_spent(_day(21), 5, levelAt: 9)],
      );

      expect(progress.rewardPoints, 5);
    });

    test('does not depend on the order of the lists', () {
      final completions = [for (var d = 1; d <= 20; d++) _done(_day(d))];
      final redemptions = [_spent(_day(11), 5)];

      final progress = replayHeroProgress(
        completions: completions.reversed,
        redemptions: redemptions,
      );

      expect(progress.rewardPoints, 5);
    });
  });

  group('replayHabit', () {
    test('ignores the completions of other habits', () {
      final replayed = replayHabit(
        habit: habitFixture(),
        completions: [_done(_day(2), habitId: 'other')],
        today: _day(2),
      );

      expect((replayed.streak, replayed.totalCompletions), (0, 0));
    });

    test('never lowers the record already saved', () {
      final habit = habitFixture().copyWith(bestStreak: 9);

      final replayed = replayHabit(
        habit: habit,
        completions: [_done(_day(2), habitId: habit.id)],
        today: _day(2),
      );

      expect(replayed.bestStreak, 9);
    });

    test('counts one completion for each day', () {
      final habit = habitFixture(frequency: Frequency.x3);

      // Two devices: two days done, not the three of the quota.
      final replayed = replayHabit(
        habit: habit,
        completions: [
          for (final at in [_day(2), _day(2, 20), _day(3)])
            Completion(
              id: '$at',
              habitId: habit.id,
              at: at,
              exp: 10,
              frequency: Frequency.x3,
            ),
        ],
        today: _day(9),
      );

      expect(
        (replayed.streak, replayed.bestStreak, replayed.totalCompletions),
        (0, 2, 2),
      );
    });

    test('does not revive a streak lost before archiving', () {
      final habit = habitFixture(archived: true);

      final replayed = replayHabit(
        habit: habit,
        completions: [
          _done(_day(2), habitId: habit.id),
          _done(_day(3), habitId: habit.id),
        ],
        today: _day(20),
      );

      expect(replayed.streak, 0);
    });

    test('keeps the streak of an archived habit as it was left', () {
      final habit = habitFixture(archived: true, streak: 2);

      final replayed = replayHabit(
        habit: habit,
        completions: [
          _done(_day(2), habitId: habit.id),
          _done(_day(3), habitId: habit.id),
        ],
        today: _day(20),
      );

      expect(replayed.streak, 2);
    });
  });

  // The replay must give the numbers the game itself saved, or a sync would
  // change the level and the streaks of the player.
  test('agrees with complete() and redeem() over random histories', () {
    for (var seed = 0; seed < 200; seed++) {
      final random = Random(seed);
      var hero = heroFixture().copyWith(level: 1, exp: 0, rewardPoints: 0);
      var habit = habitFixture().copyWith(
        streak: 0,
        bestStreak: 0,
        totalCompletions: 0,
        frequency: Frequency.values[random.nextInt(Frequency.values.length)],
      );
      final completions = <Completion>[];
      final redemptions = <Redemption>[];
      // Starts before the change of clock of the end of March.
      var day = localDay(DateTime(2026, 3, 2));

      for (var step = 0; step < 60; step++) {
        day = addLocalDays(
          day,
          random.nextInt(10) < 7 ? 1 : 1 + random.nextInt(12),
        );
        final now = DateTime(day.year, day.month, day.day, random.nextInt(24));
        if (random.nextInt(12) == 0) {
          habit = habit.copyWith(
            frequency:
                Frequency.values[random.nextInt(Frequency.values.length)],
          );
        }
        final result = complete(
          hero: hero,
          habit: habit,
          now: now,
          completionId: 'c$step',
          weekCompletions: completions.where(
            (c) => !c.at.isBefore(completionWindowStart(now)),
          ),
        );
        if (result is Completed) {
          hero = result.hero;
          habit = result.habit;
          completions.add(result.completion);
        }
        if (random.nextInt(8) == 0 && hero.rewardPoints > 0) {
          final cost = 1 + random.nextInt(hero.rewardPoints);
          hero = hero.copyWith(rewardPoints: hero.rewardPoints - cost);
          redemptions.add(_spent(now.add(const Duration(minutes: 1)), cost));
        }

        final progress = replayHeroProgress(
          completions: completions,
          redemptions: redemptions,
        );
        final replayed = replayHabit(
          habit: habit,
          completions: completions,
          today: now,
        );
        final reason = 'seed $seed, step $step';
        expect(
          (progress.level, progress.exp, progress.rewardPoints),
          (hero.level, hero.exp, hero.rewardPoints),
          reason: reason,
        );
        expect(
          (replayed.streak, replayed.bestStreak, replayed.totalCompletions),
          (habit.streak, habit.bestStreak, habit.totalCompletions),
          reason: reason,
        );
      }
    }
  });
}

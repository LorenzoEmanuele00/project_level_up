import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/domain/mission_stats.dart';
import 'package:levelup/domain/models.dart';

import 'support/fixtures.dart';
import 'support/mission_fixture.dart';

/// Whether the machine zone changes its clock in spring 2026 (Europe/Rome:
/// run with `TZ=Europe/Rome`). The DST tests are skipped otherwise.
final _hasDst =
    DateTime(2026, 3, 30).difference(DateTime(2026, 3, 29)).inHours == 23;
const _needsDst = 'needs a zone with daylight saving: run TZ=Europe/Rome';

void main() {
  MissionStats summarize() => summarizeMission(
    habits: missionHabits,
    completions: missionCompletions,
    day: missionToday,
  );

  group('summarizeMission today', () {
    test('counts the done and due habits for the ring', () {
      final today = summarize().today;

      expect((today.doneCount, today.dueCount), (1, 3));
      expect(today.questPct, closeTo(1 / 3, 1e-9));
    });

    test('sums the EXP earned today', () {
      expect(summarize().today.expToday, 20);
    });

    test('is complete at 100% when nothing is due', () {
      final stats = summarizeMission(
        habits: const [],
        completions: const [],
        day: missionToday,
      );

      expect(stats.today.dueCount, 0);
      expect(stats.today.questPct, 1);
    });
  });

  group('bestStreakOf', () {
    test('is the record over every habit, archived included', () {
      expect(bestStreakOf(missionHabits), 9);
      expect(summarize().bestStreak, 9);
    });

    test('is 0 without habits', () {
      expect(bestStreakOf(const []), 0);
    });
  });

  group('completedLast7Days', () {
    test('counts today and the six days before, archived included', () {
      expect(summarize().completedLast7Days, 8);
    });

    test('includes the sixth day back and drops the seventh and future', () {
      MissionStats at(DateTime instant) => summarizeMission(
        habits: const [],
        completions: [completionFixture(instant)],
        day: missionToday,
      );

      expect(at(DateTime(2026, 12, 11, 0, 30)).completedLast7Days, 1);
      expect(at(DateTime(2026, 12, 10, 23, 30)).completedLast7Days, 0);
      expect(at(DateTime(2026, 12, 18, 0, 30)).completedLast7Days, 0);
    });
  });

  group('weeklyRate', () {
    double rate(List<Habit> habits, List<Completion> completions) =>
        summarizeMission(
          habits: habits,
          completions: completions,
          day: missionToday,
        ).weeklyRate;

    test('is the done share of the full week quotas of active habits', () {
      expect(summarize().weeklyRate, closeTo(6 / 15, 1e-9));
    });

    test('never counts more than the quota of a habit', () {
      final completions = [
        for (var day = 14; day <= 17; day++)
          completionFixture(DateTime(2026, 12, day, 10)),
      ];

      expect(rate([habitFixture(frequency: Frequency.x2)], completions), 1);
    });

    test('uses the current frequency of the habit', () {
      expect(
        rate(
          [habitFixture(frequency: Frequency.x2)],
          [completionFixture(DateTime(2026, 12, 14, 10))],
        ),
        .5,
      );
    });

    test('is 0 without active habits', () {
      expect(rate(const [], const []), 0);
      expect(rate([habitFixture(archived: true)], const []), 0);
    });

    test('skips habits created after today', () {
      expect(
        rate(
          [
            habitFixture(),
            habitFixture(id: 'later', createdAt: DateTime(2026, 12, 18)),
          ],
          [completionFixture(DateTime(2026, 12, 14, 10))],
        ),
        closeTo(1 / 7, 1e-9),
      );
    });

    test('ignores the completions of the previous week', () {
      expect(
        rate(
          [habitFixture()],
          [completionFixture(DateTime(2026, 12, 13, 23, 30))],
        ),
        0,
      );
    });
  });

  group('week', () {
    test('goes from Monday to Sunday with completions and EXP per day', () {
      final week = summarize().week;

      expect(
        [for (final d in week) d.day],
        [for (var day = 14; day <= 20; day++) DateTime(2026, 12, day)],
      );
      expect([for (final d in week) d.completions], [2, 2, 2, 1, 0, 0, 0]);
      expect([for (final d in week) d.exp], [60, 30, 50, 20, 0, 0, 0]);
    });

    test('totals the completions and the EXP', () {
      final stats = summarize();

      expect((stats.weekCompletions, stats.weekExp), (7, 160));
    });

    List<DayPhase> phases(DateTime day) => [
      for (final d in summarizeMission(
        habits: const [],
        completions: const [],
        day: day,
      ).week)
        d.phase,
    ];

    test('marks past, today and future days', () {
      expect(phases(missionToday), [
        ...List.filled(3, DayPhase.past),
        DayPhase.today,
        ...List.filled(3, DayPhase.future),
      ]);
    });

    test('on a Monday the other days are future', () {
      expect(phases(DateTime(2026, 12, 14, 9)), [
        DayPhase.today,
        ...List.filled(6, DayPhase.future),
      ]);
    });

    test('on a Sunday the other days are past', () {
      expect(phases(DateTime(2026, 12, 20, 23)), [
        ...List.filled(6, DayPhase.past),
        DayPhase.today,
      ]);
    });

    test('cannot be modified', () {
      final week = summarize().week;

      expect(() => week.add(week.first), throwsUnsupportedError);
    });

    // Sundays of 23 and of 25 hours.
    for (final (name, sunday) in [
      ('spring', DateTime(2026, 3, 29)),
      ('autumn', DateTime(2026, 10, 25)),
    ]) {
      test('buckets the $name clock change week by calendar day', () {
        DateTime at(int back, int hour) =>
            DateTime(sunday.year, sunday.month, sunday.day - back, hour, 30);
        final stats = summarizeMission(
          habits: const [],
          completions: [
            for (final (index, instant) in [
              at(6, 0),
              at(1, 23),
              at(0, 0),
              at(0, 23),
              at(7, 23),
            ].indexed)
              completionFixture(instant, id: 'c$index'),
          ],
          day: at(0, 23),
        );

        expect([for (final d in stats.week) d.day.hour], List.filled(7, 0));
        expect(
          [for (final d in stats.week) d.completions],
          [1, 0, 0, 0, 0, 1, 2],
        );
        expect(stats.completedLast7Days, 4);
      }, skip: _hasDst ? false : _needsDst);
    }
  });

  group('consistency', () {
    test('lists the habits due today, in order, with their quota share', () {
      final rows = summarize().consistency;

      expect([for (final r in rows) r.habit.id], ['a', 'b', 'd']);
      expect([for (final r in rows) r.done], [true, false, false]);
      expect(rows[0].ratio, closeTo(3 / 7, 1e-9));
      expect(rows[1].ratio, closeTo(2 / 3, 1e-9));
      expect(rows[2].ratio, closeTo(1 / 5, 1e-9));
    });

    test('is empty when nothing is due', () {
      final stats = summarizeMission(
        habits: [habitFixture(archived: true)],
        completions: const [],
        day: missionToday,
      );

      expect(stats.consistency, isEmpty);
    });

    test('cannot be modified', () {
      final rows = summarize().consistency;

      expect(() => rows.add(rows.first), throwsUnsupportedError);
    });
  });
}

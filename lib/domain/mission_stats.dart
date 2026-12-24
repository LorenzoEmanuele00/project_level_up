import 'package:levelup/domain/calendar.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/schedule.dart';
import 'package:levelup/domain/today.dart';

/// One day of the week: what was completed and earned.
class DayStats {
  const DayStats({
    required this.day,
    required this.completions,
    required this.exp,
    required this.phase,
  });

  /// The local day, at 00:00.
  final DateTime day;
  final int completions;
  final int exp;
  final DayPhase phase;
}

/// How much of this week's quota a habit due today has covered.
class HabitConsistency {
  const HabitConsistency({
    required this.habit,
    required this.done,
    required this.ratio,
  });

  final Habit habit;

  /// Whether it was already completed today.
  final bool done;

  /// Completions of the week over the weekly quota, from 0 to 1.
  final double ratio;
}

/// What the mission sheet shows about one local day.
///
/// Immutable.
class MissionStats {
  const MissionStats({
    required this.today,
    required this.bestStreak,
    required this.completedLast7Days,
    required this.weeklyRate,
    required this.week,
    required this.consistency,
  });

  /// The due habits, the ring share and the EXP of the day.
  final TodaySummary today;

  /// The all-time record streak, archived habits included.
  final int bestStreak;

  /// Completions of today and of the six days before, archived habits
  /// included.
  final int completedLast7Days;

  /// Share, from 0 to 1, of this week's quotas of the active habits already
  /// done; 0 without active habits.
  final double weeklyRate;

  /// The current week from Monday to Sunday; cannot be modified.
  final List<DayStats> week;

  /// One entry per habit due today, in the order of [today]; cannot be
  /// modified.
  final List<HabitConsistency> consistency;

  /// Completions of the week so far, archived habits included.
  int get weekCompletions => week.fold(0, (sum, d) => sum + d.completions);

  /// EXP earned in the week so far, archived habits included.
  int get weekExp => week.fold(0, (sum, d) => sum + d.exp);
}

/// Summarises the mission of the local day of [day].
///
/// [habits] are all the habits, archived ones included: their history still
/// counts. [completions] must cover the window of `completionWindowStart` to
/// `completionWindowEnd` for [day].
MissionStats summarizeMission({
  required List<Habit> habits,
  required Iterable<Completion> completions,
  required DateTime day,
}) {
  final today = localDay(day);
  final window = completions.toList(growable: false);
  final summary = summarizeToday(
    habits: habits,
    completions: window,
    day: today,
  );
  return MissionStats(
    today: summary,
    bestStreak: bestStreakOf(habits),
    completedLast7Days: window.where((c) {
      final daysAgo = localDaysBetween(c.at, today);
      return daysAgo >= 0 && daysAgo < DateTime.daysPerWeek;
    }).length,
    weeklyRate: _weeklyRate(habits, window, today),
    week: _week(window, today),
    consistency: List.unmodifiable([
      for (final due in summary.dueHabits) _consistency(due, window, today),
    ]),
  );
}

HabitConsistency _consistency(
  DueHabit due,
  List<Completion> completions,
  DateTime today,
) {
  final quota = effectiveQuota(due.habit, startOfWeek(today));
  return HabitConsistency(
    habit: due.habit,
    done: due.done,
    ratio: _doneThisWeek(due.habit, completions, today, quota) / quota,
  );
}

/// The days from the Monday of [today]'s week to its Sunday. Days are found
/// by calendar date, so a 23 or 25 hour day is a day like the others.
List<DayStats> _week(List<Completion> completions, DateTime today) {
  final weekStart = startOfWeek(today);
  final todayIndex = localDaysBetween(weekStart, today);
  return List.unmodifiable([
    for (var index = 0; index < DateTime.daysPerWeek; index++)
      _day(
        addLocalDays(weekStart, index),
        index > todayIndex
            ? const []
            : completions.where(
                (c) => localDaysBetween(weekStart, c.at) == index,
              ),
        index.compareTo(todayIndex),
      ),
  ]);
}

DayStats _day(DateTime day, Iterable<Completion> completions, int order) =>
    DayStats(
      day: day,
      completions: completions.length,
      exp: completions.fold(0, (sum, c) => sum + c.exp),
      phase: order < 0
          ? DayPhase.past
          : order == 0
          ? DayPhase.today
          : DayPhase.future,
    );

/// Completions of [habit] from the Monday of [today]'s week to [today], never
/// more than [quota].
int _doneThisWeek(
  Habit habit,
  List<Completion> completions,
  DateTime today,
  int quota,
) {
  final weekStart = startOfWeek(today);
  final todayIndex = localDaysBetween(weekStart, today);
  final done = completions.where((c) {
    final index = localDaysBetween(weekStart, c.at);
    return c.habitId == habit.id && index >= 0 && index <= todayIndex;
  }).length;
  return done < quota ? done : quota;
}

double _weeklyRate(
  List<Habit> habits,
  List<Completion> completions,
  DateTime today,
) {
  var done = 0;
  var total = 0;
  for (final habit in habits) {
    if (habit.archived || localDay(habit.createdAt).isAfter(today)) continue;
    final quota = effectiveQuota(habit, startOfWeek(today));
    done += _doneThisWeek(habit, completions, today, quota);
    total += quota;
  }
  return total == 0 ? 0 : done / total;
}

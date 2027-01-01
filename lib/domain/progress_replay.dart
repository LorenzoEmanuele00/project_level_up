import 'package:levelup/domain/calendar.dart';
import 'package:levelup/domain/game_config.dart';
import 'package:levelup/domain/game_rules.dart';
import 'package:levelup/domain/models.dart';

/// Rebuilds the counters of the game from the recorded history, for when two
/// devices put their histories together and neither saved total is right.
///
/// What both devices did counts once: a habit completed on the same day, a
/// reward redeemed twice. Days are those of the zone the replay runs in, as
/// completions do not store their own.

/// Level, EXP and reward points after every completion and redemption, played
/// from the oldest.
///
/// A redemption the points cannot cover any more (two devices spent different
/// rewards with the same points) stands, and leaves zero points: there is no
/// debt to earn back. One dated before its level was reached (the clock was
/// moved back) is charged when the replay gets to that level.
({int level, int exp, int rewardPoints}) replayHeroProgress({
  required Iterable<Completion> completions,
  required Iterable<Redemption> redemptions,
  GameConfig config = GameConfig.standard,
}) {
  var level = 1;
  var exp = 0;
  var points = 0;
  var waiting = _onePerReward(redemptions);

  void charge(bool Function(Redemption) due) {
    for (final redemption in waiting.where(due)) {
      final left = points - redemption.cost;
      points = left < 0 ? 0 : left;
    }
    waiting = [
      for (final r in waiting)
        if (!due(r)) r,
    ];
  }

  for (final completion in _onePerDay(completions)) {
    // Strictly before: at the same instant the points are earned first.
    charge((r) => r.at.isBefore(completion.at) && r.levelAt <= level);
    final progress = applyExp(
      level: level,
      exp: exp,
      rp: points,
      gainedExp: completion.exp,
      config: config,
    );
    level = progress.level;
    exp = progress.exp;
    points = progress.rp;
  }
  charge((_) => true);
  return (level: level, exp: exp, rewardPoints: points);
}

/// [completions] from the oldest, with one for each habit and day.
List<Completion> _onePerDay(Iterable<Completion> completions) {
  final sorted = completions.toList()..sort((a, b) => a.at.compareTo(b.at));
  final seen = <(String, DateTime)>{};
  return [
    for (final c in sorted)
      if (seen.add((c.habitId, localDay(c.at)))) c,
  ];
}

/// [redemptions] from the oldest, with one for each reward.
List<Redemption> _onePerReward(Iterable<Redemption> redemptions) {
  final sorted = redemptions.toList()..sort((a, b) => a.at.compareTo(b.at));
  final seen = <String>{};
  return [
    for (final r in sorted)
      if (seen.add(r.rewardId ?? r.id)) r,
  ];
}

/// [habit] with streak, record and total rebuilt from [completions], judged as
/// of [today] by the same rules as the game.
///
/// The record never goes below the one already saved. An archived habit is not
/// judged against [today]: it keeps the streak of its last completion, unless
/// the saved one shows it was already lost when the habit was archived.
Habit replayHabit({
  required Habit habit,
  required Iterable<Completion> completions,
  required DateTime today,
}) {
  final history = _onePerDay(completions.where((c) => c.habitId == habit.id));

  var replayed = habit.copyWith(streak: 0);
  var best = habit.bestStreak;
  // Only the last two weeks decide whether a streak survives.
  var recent = const <Completion>[];
  for (final completion in history) {
    final from = completionWindowStart(completion.at);
    recent = [
      for (final c in recent)
        if (!c.at.isBefore(from)) c,
    ];
    final alive = refreshStreak(
      replayed,
      today: completion.at,
      completions: recent,
    );
    replayed = alive.copyWith(streak: alive.streak + 1);
    if (replayed.streak > best) best = replayed.streak;
    recent = [...recent, completion];
  }

  if (!replayed.archived) {
    replayed = refreshStreak(replayed, today: today, completions: recent);
  } else if (habit.streak == 0) {
    replayed = replayed.copyWith(streak: 0);
  }
  return replayed.copyWith(bestStreak: best, totalCompletions: history.length);
}

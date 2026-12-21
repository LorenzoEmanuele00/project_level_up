import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/reward_providers.dart';

/// Every habit, archived ones included: the record streak must survive
/// archiving.
final _allHabitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(gameRepositoryProvider).watchHabits(includeArchived: true),
);

/// How many completions have ever been recorded.
final _completionCountProvider = StreamProvider<int>(
  (ref) => ref.watch(gameRepositoryProvider).watchCompletionCount(),
);

/// The numbers the medals are measured with, or null while there is no hero.
final medalMetricsProvider = FutureProvider<MedalMetrics?>((ref) async {
  final hero = await ref.watch(heroProvider.future);
  if (hero == null) return null;
  // Subscribe to all three before waiting, so they load in parallel.
  final habitsLoad = ref.watch(_allHabitsProvider.future);
  final completionsLoad = ref.watch(_completionCountProvider.future);
  final redemptionsLoad = ref.watch(redemptionsProvider.future);
  final habits = await habitsLoad;
  final completions = await completionsLoad;
  final redemptions = await redemptionsLoad;
  return MedalMetrics(
    bestStreak: habits.fold(
      0,
      (best, h) => h.bestStreak > best ? h.bestStreak : best,
    ),
    totalCompletions: completions,
    level: hero.level,
    redemptions: redemptions.length,
  );
});

/// The progress of the four medal tracks; empty while there is no hero.
final medalProgressProvider = FutureProvider<List<MedalProgress>>((ref) async {
  final metrics = await ref.watch(medalMetricsProvider.future);
  return metrics == null ? const [] : medalProgressFor(metrics);
});

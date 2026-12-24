import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/mission_stats.dart';
import 'package:levelup/state/habit_providers.dart';
import 'package:levelup/state/today_providers.dart';

/// What the mission sheet shows.
///
/// Synchronous like [todaySummaryProvider]: while the sources reload (for
/// example at midnight) the previous value stays.
final missionStatsProvider = Provider<AsyncValue<MissionStats>>((ref) {
  final day = ref.watch(todayProvider);
  final habits = ref.watch(allHabitsProvider);
  final completions = ref.watch(completionWindowProvider);

  final failure = habits.hasError ? habits : completions;
  if (failure.hasError) {
    return AsyncError(failure.error!, failure.stackTrace ?? StackTrace.empty);
  }
  final loadedHabits = habits.value;
  final loadedCompletions = completions.value;
  if (loadedHabits == null || loadedCompletions == null) {
    return const AsyncLoading();
  }
  return AsyncData(
    summarizeMission(
      habits: loadedHabits,
      completions: loadedCompletions,
      day: day,
    ),
  );
});

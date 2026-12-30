import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/schedule.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/today_providers.dart';

/// Every habit, archived ones included (the "all habits" list filters them).
final allHabitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(gameRepositoryProvider).watchHabits(includeArchived: true),
);

/// The habit with [id], archived or not; null when there is none. It follows
/// the stored habit, so an open detail sheet shows the new streak and totals.
final habitProvider = Provider.family<AsyncValue<Habit?>, String>((ref, id) {
  final habits = ref.watch(allHabitsProvider);
  return habits.whenData(
    (all) => all.where((habit) => habit.id == id).firstOrNull,
  );
});

/// Whether the habit with [id] was already completed today; null while the
/// habit or the completions are still loading (so a screen does not offer to
/// complete a habit that is in fact done). False for an unknown habit.
final habitDoneTodayProvider = Provider.family<bool?, String>((ref, id) {
  final loaded = ref.watch(habitProvider(id));
  final completions = ref.watch(completionWindowProvider).value;
  if (!loaded.hasValue || completions == null) return null;
  final habit = loaded.value;
  if (habit == null) return false;
  return isDoneOn(habit, ref.watch(todayProvider), completions);
});

/// Archives and restores habits. A failure is reported to [FlutterError] and
/// not thrown, so a button handler never leaves an unhandled error behind; the
/// user is told with a toast.
class HabitActions {
  const HabitActions(this._ref);

  final Ref _ref;

  /// Archives the habit; false when it failed (the error is reported).
  Future<bool> archive(String habitId) => _run(
    habitId,
    'archiving',
    ErrorNotice.archive,
    (repo, now) => repo.archiveHabit(habitId, now),
  );

  /// Restores the habit; false when it failed (the error is reported).
  Future<bool> restore(String habitId) => _run(
    habitId,
    'restoring',
    ErrorNotice.restore,
    (repo, now) => repo.unarchiveHabit(habitId, now),
  );

  Future<bool> _run(
    String habitId,
    String what,
    ErrorNotice notice,
    Future<void> Function(GameRepository repo, DateTime now) action,
  ) async {
    try {
      await action(
        _ref.read(gameRepositoryProvider),
        _ref.read(clockProvider)(),
      );
      return true;
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: sanitizedError(error),
          stack: stackTrace,
          library: 'levelup',
          context: ErrorDescription('while $what a habit'),
        ),
      );
      _ref.read(errorNoticeProvider.notifier).show(notice);
      return false;
    }
  }
}

final habitActionsProvider = Provider<HabitActions>(HabitActions.new);

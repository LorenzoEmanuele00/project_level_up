import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/mission_providers.dart';

class _FailingRepository extends InMemoryGameRepository {
  _FailingRepository({this.habitsFail = false, this.completionsFail = false});

  final bool habitsFail;
  final bool completionsFail;

  @override
  Stream<List<Habit>> watchHabits({bool includeArchived = false}) => habitsFail
      ? Stream.error(StateError('habits'))
      : super.watchHabits(includeArchived: includeArchived);

  @override
  Stream<List<Completion>> watchCompletionsBetween(
    DateTime from,
    DateTime to,
  ) => completionsFail
      ? Stream.error(StateError('completions'))
      : super.watchCompletionsBetween(from, to);
}

Future<Habit> _seed(InMemoryGameRepository repo) async {
  final hero = await repo.createHero(
    avatarMode: AvatarMode.initial,
    accent: AccentKey.sage,
    theme: ThemeKey.light,
    now: DateTime(2026, 12, 1),
  );
  return repo.createHabit(
    heroId: hero.id,
    name: 'Read',
    icon: 'book',
    difficulty: Difficulty.medium,
    frequency: Frequency.daily,
    hue: HabitHue.teal,
    now: DateTime(2026, 12, 1),
  );
}

/// Runs [body] with a container, disposed inside the test body so that the
/// midnight timer is not left pending.
void _scenario(
  String description,
  InMemoryGameRepository repo,
  Future<void> Function(
    WidgetTester tester,
    ProviderContainer container,
    void Function(DateTime now) setNow,
  )
  body,
) {
  testWidgets(description, (tester) async {
    var now = DateTime(2026, 12, 17, 23, 59);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        gameRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    try {
      await body(tester, container, (value) => now = value);
    } finally {
      container.dispose();
    }
  });
}

Future<void> _flush(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 1));
  }
}

void main() {
  _scenario('is loading before the sources emit', InMemoryGameRepository(), (
    tester,
    container,
    _,
  ) async {
    container.listen(missionStatsProvider, (_, _) {});

    expect(container.read(missionStatsProvider).isLoading, isTrue);
  });

  for (final (name, repo) in [
    ('habits', _FailingRepository(habitsFail: true)),
    ('completions', _FailingRepository(completionsFail: true)),
  ]) {
    _scenario('reports an error of the $name', repo, (
      tester,
      container,
      _,
    ) async {
      container.listen(missionStatsProvider, (_, _) {});
      await _flush(tester);

      final stats = container.read(missionStatsProvider);
      expect(stats.hasError, isTrue);
      expect(stats.error, isA<StateError>());
    });
  }

  final completing = InMemoryGameRepository();
  _scenario('updates after a completion', completing, (
    tester,
    container,
    _,
  ) async {
    final habit = (await tester.runAsync(() => _seed(completing)))!;
    container.listen(missionStatsProvider, (_, _) {});
    await _flush(tester);
    expect(container.read(missionStatsProvider).value!.today.doneCount, 0);

    await tester.runAsync(
      () => completing.completeHabit(habit.id, DateTime(2026, 12, 17, 12)),
    );
    await _flush(tester);

    final today = container.read(missionStatsProvider).value!.today;
    expect((today.doneCount, today.expToday), (1, 20));
  });

  final midnight = InMemoryGameRepository();
  _scenario('moves to the new day at midnight', midnight, (
    tester,
    container,
    setNow,
  ) async {
    final habit = (await tester.runAsync(() => _seed(midnight)))!;
    await tester.runAsync(
      () => midnight.completeHabit(habit.id, DateTime(2026, 12, 17, 12)),
    );
    container.listen(missionStatsProvider, (_, _) {});
    await _flush(tester);
    expect(container.read(missionStatsProvider).value!.today.doneCount, 1);

    setNow(DateTime(2026, 12, 18, 0, 0, 1));
    await tester.pump(const Duration(minutes: 2));
    await _flush(tester);

    final today = container.read(missionStatsProvider).value!.today;
    expect((today.doneCount, today.expToday), (0, 0));
  });
}

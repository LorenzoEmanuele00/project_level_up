import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/medal_providers.dart';

final _now = DateTime(2026, 12, 21, 9);

void main() {
  late InMemoryGameRepository repo;
  late ProviderContainer container;
  late GameHero hero;

  setUp(() async {
    repo = InMemoryGameRepository();
    hero = await repo.createHero(
      avatarMode: AvatarMode.initial,
      accent: AccentKey.terracotta,
      theme: ThemeKey.light,
      now: _now,
    );
    container = ProviderContainer(
      overrides: [gameRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    container.listen(medalProgressProvider, (_, _) {});
  });

  Future<Habit> newHabit() => repo.createHabit(
    heroId: hero.id,
    name: 'Read',
    icon: 'book',
    difficulty: Difficulty.easy,
    frequency: Frequency.daily,
    hue: HabitHue.teal,
    now: _now,
  );

  Future<MedalMetrics?> metrics() =>
      container.read(medalMetricsProvider.future);

  test('a new hero has every metric at its starting value', () async {
    expect(
      await metrics(),
      const MedalMetrics(
        bestStreak: 0,
        totalCompletions: 0,
        level: 1,
        redemptions: 0,
      ),
    );
  });

  test('counts completions and takes the best streak of the habits', () async {
    final habit = await newHabit();
    await repo.completeHabit(habit.id, _now);

    final result = (await metrics())!;

    expect(result.totalCompletions, 1);
    expect(result.bestStreak, 1);
  });

  test('keeps the record streak of an archived habit', () async {
    final habit = await newHabit();
    await repo.completeHabit(habit.id, _now);

    await repo.archiveHabit(habit.id, _now);

    final result = (await metrics())!;
    expect(result.bestStreak, 1);
    expect(result.totalCompletions, 1);
  });

  test('has no metrics while there is no hero', () async {
    final empty = ProviderContainer(
      overrides: [
        gameRepositoryProvider.overrideWithValue(InMemoryGameRepository()),
      ],
    );
    addTearDown(empty.dispose);
    empty.listen(medalProgressProvider, (_, _) {});

    expect(await empty.read(medalProgressProvider.future), isEmpty);
  });

  test('medalProgressProvider lists the four tracks of the hero', () async {
    final progress = await container.read(medalProgressProvider.future);

    expect(progress.map((p) => p.track), MedalTrack.values);
    expect(progress.every((p) => p.earned == null), isTrue);
  });
}

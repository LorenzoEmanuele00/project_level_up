import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/app/app.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';

/// The clock of the app fixture: a Thursday morning.
final fixtureNow = DateTime(2026, 12, 17, 9);

/// Runs the whole app on an in-memory repository, for tests that open sheets
/// and follow routes.
class AppFixture {
  AppFixture(this.tester) : repo = InMemoryGameRepository();

  final WidgetTester tester;
  final InMemoryGameRepository repo;
  late final GameHero hero;

  Future<void> seedHero() async {
    hero = (await tester.runAsync(
      () => repo.createHero(
        avatarMode: AvatarMode.initial,
        accent: AccentKey.terracotta,
        theme: ThemeKey.light,
        now: fixtureNow,
        name: 'Lorenzo',
      ),
    ))!;
  }

  Future<Habit> addHabit(
    String name, {
    Frequency frequency = Frequency.daily,
    Difficulty difficulty = Difficulty.medium,
    bool archived = false,
  }) async {
    final habit = (await tester.runAsync(
      () => repo.createHabit(
        heroId: hero.id,
        name: name,
        icon: 'book',
        difficulty: difficulty,
        frequency: frequency,
        hue: HabitHue.teal,
        now: DateTime(2026, 12, 1),
      ),
    ))!;
    if (archived) {
      await tester.runAsync(() => repo.archiveHabit(habit.id, fixtureNow));
    }
    return habit;
  }

  Future<void> complete(Habit habit) async {
    await tester.runAsync(() => repo.completeHabit(habit.id, fixtureNow));
  }

  Future<void> pump({
    Locale locale = const Locale('it'),
    bool disableAnimations = false,
  }) async {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: disableAnimations);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(() => fixtureNow),
        ],
        child: const LevelUpApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}

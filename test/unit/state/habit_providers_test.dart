import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/habit_providers.dart';

final _now = DateTime(2026, 12, 17, 9);

class _Harness {
  _Harness() {
    container = ProviderContainer(
      overrides: [
        gameRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => _now),
      ],
    );
    addTearDown(container.dispose);
  }

  final repo = InMemoryGameRepository();
  late final ProviderContainer container;
  late final GameHero hero;

  Future<void> seedHero() async {
    hero = await repo.createHero(
      avatarMode: AvatarMode.initial,
      accent: AccentKey.terracotta,
      theme: ThemeKey.light,
      now: _now,
    );
  }

  var _created = 0;

  /// Each habit is created a minute after the previous one, so their order is
  /// stable.
  Future<Habit> addHabit(String name, {Frequency? frequency}) =>
      repo.createHabit(
        heroId: hero.id,
        name: name,
        icon: 'book',
        difficulty: Difficulty.medium,
        frequency: frequency ?? Frequency.daily,
        hue: HabitHue.teal,
        now: _now.add(Duration(minutes: _created++)),
      );

  /// Keeps the stream providers alive and lets them emit.
  Future<void> settle(List<ProviderListenable<Object?>> providers) async {
    for (final provider in providers) {
      container.listen(provider, (_, _) {});
    }
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  group('allHabitsProvider', () {
    test('includes archived habits', () async {
      final h = _Harness();
      await h.seedHero();
      final kept = await h.addHabit('Leggere');
      final gone = await h.addHabit('Correre');
      await h.repo.archiveHabit(gone.id, _now);
      await h.settle([allHabitsProvider]);

      final habits = h.container.read(allHabitsProvider).requireValue;

      expect(habits.map((x) => x.id), [kept.id, gone.id]);
    });
  });

  group('habitProvider', () {
    test('gives the habit with that id, archived or not', () async {
      final h = _Harness();
      await h.seedHero();
      final habit = await h.addHabit('Leggere');
      await h.repo.archiveHabit(habit.id, _now);
      await h.settle([allHabitsProvider, habitProvider(habit.id)]);

      final found = h.container.read(habitProvider(habit.id)).requireValue;

      expect(found?.archived, isTrue);
    });

    test('is null for an unknown id', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle([allHabitsProvider, habitProvider('nope')]);

      expect(h.container.read(habitProvider('nope')).requireValue, isNull);
    });
  });

  group('habitDoneTodayProvider', () {
    test('turns true once the habit is completed today', () async {
      final h = _Harness();
      await h.seedHero();
      final habit = await h.addHabit('Leggere');
      await h.settle([allHabitsProvider, habitDoneTodayProvider(habit.id)]);
      expect(h.container.read(habitDoneTodayProvider(habit.id)), isFalse);

      await h.repo.completeHabit(habit.id, _now);
      await h.settle([]);

      expect(h.container.read(habitDoneTodayProvider(habit.id)), isTrue);
    });

    test('is false for an unknown id', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle([allHabitsProvider, habitDoneTodayProvider('nope')]);

      expect(h.container.read(habitDoneTodayProvider('nope')), isFalse);
    });

    test(
      'is unknown (null) until the habit and the completions load',
      () async {
        final h = _Harness();
        await h.seedHero();
        final habit = await h.addHabit('Leggere');

        expect(h.container.read(habitDoneTodayProvider(habit.id)), isNull);
      },
    );
  });

  group('habitActionsProvider', () {
    test('archive and restore move the habit out and back in', () async {
      final h = _Harness();
      await h.seedHero();
      final habit = await h.addHabit('Leggere');
      final actions = h.container.read(habitActionsProvider);

      await actions.archive(habit.id);
      expect(await h.repo.watchHabits().first, isEmpty);

      await actions.restore(habit.id);
      expect((await h.repo.watchHabits().first).single.id, habit.id);
    });

    test('a failure is reported and not thrown', () async {
      final h = _Harness();
      await h.seedHero();
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);

      await h.container.read(habitActionsProvider).archive('nope');

      expect(reported, hasLength(1));
      expect(
        h.container.read(errorNoticeProvider)?.notice,
        ErrorNotice.archive,
      );

      await h.container.read(habitActionsProvider).restore('nope');

      expect(
        h.container.read(errorNoticeProvider)?.notice,
        ErrorNotice.restore,
      );
    });
  });
}

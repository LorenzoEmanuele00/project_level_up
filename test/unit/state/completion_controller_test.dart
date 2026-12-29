import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/state/completion_controller.dart';
import 'package:levelup/state/game_providers.dart';

final _now = DateTime(2026, 11, 30, 9);

/// An in-memory repository whose `completeHabit` can be held back or made to
/// fail, to exercise the controller's guards.
class _ControlledRepository extends InMemoryGameRepository {
  Object? completeError;
  Completer<void>? gate;
  int completeCalls = 0;

  @override
  Future<CompletionResult> completeHabit(String habitId, DateTime now) async {
    completeCalls++;
    final error = completeError;
    if (error != null) throw error;
    await gate?.future;
    return super.completeHabit(habitId, now);
  }
}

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

  final repo = _ControlledRepository();
  late final ProviderContainer container;
  late final GameHero hero;

  CompletionController get controller =>
      container.read(completionControllerProvider.notifier);

  Completed? get shown => container.read(completionControllerProvider);

  Future<void> seedHero() async {
    hero = await repo.createHero(
      avatarMode: AvatarMode.initial,
      accent: AccentKey.terracotta,
      theme: ThemeKey.light,
      now: _now,
    );
  }

  Future<Habit> addHabit(
    String name, {
    Difficulty difficulty = Difficulty.hard,
  }) => repo.createHabit(
    heroId: hero.id,
    name: name,
    icon: 'book',
    difficulty: difficulty,
    frequency: Frequency.daily,
    hue: HabitHue.teal,
    now: DateTime(2026, 11, 1),
  );

  Future<GameHero> currentHero() async => (await repo.watchHero().first)!;
}

Future<_Harness> _harness() async {
  final harness = _Harness();
  await harness.seedHero();
  return harness;
}

void main() {
  group('CompletionController', () {
    test('starts with nothing to celebrate', () async {
      final h = await _harness();

      expect(h.shown, isNull);
    });

    test('shows the EXP gain after a completion without level up', () async {
      final h = await _harness();
      final habit = await h.addHabit('Leggere');

      await h.controller.complete(habit.id);

      final shown = h.shown;
      expect(shown, isNotNull);
      expect(shown!.feedback, isA<ExpGained>());
      expect(shown.hero.exp, 40);
      expect((await h.currentHero()).exp, 40);
    });

    test('shows the level up when the completion crosses a level', () async {
      final h = await _harness();
      final first = await h.addHabit('Uno');
      final second = await h.addHabit('Due');
      final third = await h.addHabit('Tre');
      await h.controller.complete(first.id);
      h.controller.dismiss();
      await h.controller.complete(second.id);
      h.controller.dismiss();

      await h.controller.complete(third.id);

      final feedback = h.shown!.feedback;
      expect(feedback, isA<LevelledUp>());
      expect((feedback as LevelledUp).newLevel, 2);
      expect(h.shown!.hero.level, 2);
    });

    test('dismiss clears the celebration', () async {
      final h = await _harness();
      final habit = await h.addHabit('Leggere');
      await h.controller.complete(habit.id);

      h.controller.dismiss();

      expect(h.shown, isNull);
    });

    test('a habit already done today shows nothing and adds no EXP', () async {
      final h = await _harness();
      final habit = await h.addHabit('Leggere');
      await h.controller.complete(habit.id);
      h.controller.dismiss();

      await h.controller.complete(habit.id);

      expect(h.shown, isNull);
      expect((await h.currentHero()).exp, 40);
    });

    test('a second tap while the first is in flight is ignored', () async {
      final h = await _harness();
      final habit = await h.addHabit('Leggere');
      h.repo.gate = Completer<void>();

      final first = h.controller.complete(habit.id);
      final second = h.controller.complete(habit.id);
      h.repo.gate!.complete();
      await Future.wait([first, second]);

      expect(h.repo.completeCalls, 1);
      expect((await h.currentHero()).exp, 40);
    });

    test('keeps the first celebration on screen while another waits', () async {
      final h = await _harness();
      final first = await h.addHabit('Uno');
      final second = await h.addHabit('Due');
      await h.controller.complete(first.id);

      await h.controller.complete(second.id);

      expect(h.shown!.habit.id, first.id);
      expect((await h.currentHero()).exp, 80);
    });

    test('shows the queued celebration when the first is dismissed', () async {
      final h = await _harness();
      final first = await h.addHabit('Uno');
      final second = await h.addHabit('Due');
      await h.controller.complete(first.id);
      await h.controller.complete(second.id);

      h.controller.dismiss();

      expect(h.shown!.habit.id, second.id);
      expect(h.shown!.hero.exp, 80);
    });

    test('shows queued celebrations in order, then nothing', () async {
      final h = await _harness();
      final habits = [
        for (final name in ['Uno', 'Due', 'Tre']) await h.addHabit(name),
      ];
      for (final habit in habits) {
        await h.controller.complete(habit.id);
      }
      final order = <String>[];

      while (h.shown != null) {
        order.add(h.shown!.habit.id);
        h.controller.dismiss();
      }

      expect(order, [for (final habit in habits) habit.id]);
    });

    test('dismiss with an empty queue clears the screen', () async {
      final h = await _harness();
      final habit = await h.addHabit('Uno');
      await h.controller.complete(habit.id);

      h.controller.dismiss();
      h.controller.dismiss();

      expect(h.shown, isNull);
    });

    test('a level up does not replace the EXP overlay: it waits', () async {
      final h = await _harness();
      final first = await h.addHabit('Uno');
      final second = await h.addHabit('Due');
      final third = await h.addHabit('Tre');
      await h.controller.complete(first.id);
      await h.controller.complete(second.id);
      await h.controller.complete(third.id);
      expect(h.shown!.feedback, isA<ExpGained>());
      expect(h.shown!.habit.id, first.id);

      h.controller.dismiss();
      expect(h.shown!.habit.id, second.id);
      h.controller.dismiss();

      expect(h.shown!.feedback, isA<LevelledUp>());
      expect(h.shown!.habit.id, third.id);
    });

    test('a failed completion in a burst does not drop the others', () async {
      final h = await _harness();
      final first = await h.addHabit('Uno');
      final second = await h.addHabit('Due');
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      await h.controller.complete(first.id);
      h.repo.completeError = StateError('disk full');
      await h.controller.complete(second.id);

      h.controller.dismiss();

      expect(reported, hasLength(1));
      expect(h.shown, isNull);
    });

    test('reports a failure, shows nothing and allows a retry', () async {
      final h = await _harness();
      final habit = await h.addHabit('Leggere');
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      h.repo.completeError = StateError('disk full');

      await h.controller.complete(habit.id);

      expect(h.shown, isNull);
      expect(reported, hasLength(1));
      expect(
        reported.single.exception,
        isA<SanitizedError>().having((e) => e.type, 'type', StateError),
      );

      h.repo.completeError = null;
      await h.controller.complete(habit.id);
      expect(h.shown, isNotNull);
    });
  });
}

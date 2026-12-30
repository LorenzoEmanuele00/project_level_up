import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/theme_settings.dart';
import 'package:material_ui/material_ui.dart';

final _now = DateTime(2026, 12, 21, 9);

class _FailingRepository extends InMemoryGameRepository {
  @override
  Future<GameHero> updateHeroAppearance({
    required String heroId,
    required AccentKey accent,
    required ThemeKey theme,
    required DateTime now,
  }) => Future.error(StateError('disk full'));
}

/// Saves wait for the test: each call is a [Completer] to finish by hand,
/// with success or with an error.
class _ManualRepository extends InMemoryGameRepository {
  final calls = <Completer<void>>[];

  @override
  Future<GameHero> updateHeroAppearance({
    required String heroId,
    required AccentKey accent,
    required ThemeKey theme,
    required DateTime now,
  }) async {
    final gate = Completer<void>();
    calls.add(gate);
    await gate.future;
    return super.updateHeroAppearance(
      heroId: heroId,
      accent: accent,
      theme: theme,
      now: now,
    );
  }
}

ProviderContainer _container(InMemoryGameRepository repo) {
  final container = ProviderContainer(
    overrides: [
      gameRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<GameHero> _createHero(
  InMemoryGameRepository repo, {
  AccentKey accent = AccentKey.terracotta,
  ThemeKey theme = ThemeKey.light,
}) => repo.createHero(
  avatarMode: AvatarMode.initial,
  accent: accent,
  theme: theme,
  now: _now,
);

/// Reads the settings once the hero stream has been delivered.
Future<ThemeSettings> _settings(ProviderContainer container) async {
  container.listen(themeSettingsProvider, (_, _) {});
  await container.read(heroProvider.future);
  return container.read(themeSettingsProvider);
}

void main() {
  group('themeSettingsProvider', () {
    test('starts light and terracotta while there is no hero', () async {
      final container = _container(InMemoryGameRepository());

      final settings = await _settings(container);

      expect(settings.brightness, Brightness.light);
      expect(settings.accent, AccentKey.terracotta);
    });

    test('restores accent and theme saved on the hero', () async {
      final repo = InMemoryGameRepository();
      await _createHero(repo, accent: AccentKey.sage, theme: ThemeKey.dark);
      final container = _container(repo);

      final settings = await _settings(container);

      expect(settings.accent, AccentKey.sage);
      expect(settings.brightness, Brightness.dark);
    });

    test('setAccent updates only the accent and saves it', () async {
      final repo = InMemoryGameRepository();
      final hero = await _createHero(repo);
      final container = _container(repo);
      await _settings(container);

      await container
          .read(themeSettingsProvider.notifier)
          .setAccent(AccentKey.rose);

      final settings = container.read(themeSettingsProvider);
      expect(settings.accent, AccentKey.rose);
      expect(settings.brightness, Brightness.light);
      final saved = (await repo.watchHero().first)!;
      expect(
        (saved.id, saved.accent, saved.theme),
        (hero.id, AccentKey.rose, ThemeKey.light),
      );
    });

    test('setBrightness updates only the brightness and saves it', () async {
      final repo = InMemoryGameRepository();
      await _createHero(repo, accent: AccentKey.amber);
      final container = _container(repo);
      await _settings(container);

      await container
          .read(themeSettingsProvider.notifier)
          .setBrightness(Brightness.dark);

      final settings = container.read(themeSettingsProvider);
      expect(settings.brightness, Brightness.dark);
      expect(settings.accent, AccentKey.amber);
      final saved = (await repo.watchHero().first)!;
      expect((saved.accent, saved.theme), (AccentKey.amber, ThemeKey.dark));
    });

    test('a new container restores what the previous one saved', () async {
      final repo = InMemoryGameRepository();
      await _createHero(repo);
      final first = _container(repo);
      await _settings(first);
      final notifier = first.read(themeSettingsProvider.notifier);
      await notifier.setAccent(AccentKey.slate);
      await notifier.setBrightness(Brightness.dark);

      final second = await _settings(_container(repo));

      expect(second.accent, AccentKey.slate);
      expect(second.brightness, Brightness.dark);
    });

    test('without a hero it changes the value in memory only', () async {
      final container = _container(InMemoryGameRepository());
      await _settings(container);

      await container
          .read(themeSettingsProvider.notifier)
          .setAccent(AccentKey.rose);

      expect(container.read(themeSettingsProvider).accent, AccentKey.rose);
    });

    test('updates produce a new immutable value', () async {
      final container = _container(InMemoryGameRepository());
      final before = await _settings(container);

      await container
          .read(themeSettingsProvider.notifier)
          .setAccent(AccentKey.amber);

      final after = container.read(themeSettingsProvider);
      expect(after, isNot(same(before)));
      expect(before.accent, AccentKey.terracotta);
    });

    test('goes back to the previous value when saving fails', () async {
      final repo = _FailingRepository();
      await _createHero(repo);
      final container = _container(repo);
      await _settings(container);
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);

      await container
          .read(themeSettingsProvider.notifier)
          .setAccent(AccentKey.rose);

      expect(
        container.read(themeSettingsProvider).accent,
        AccentKey.terracotta,
      );
      expect(reported, hasLength(1));
      expect(
        reported.single.exception,
        isA<SanitizedError>().having((e) => e.type, 'type', StateError),
      );
    });

    group('overlapping saves', () {
      late _ManualRepository repo;
      late ProviderContainer container;
      late List<FlutterErrorDetails> reported;

      setUp(() async {
        repo = _ManualRepository();
        await _createHero(repo);
        container = _container(repo);
        await _settings(container);
        reported = [];
        final previous = FlutterError.onError;
        FlutterError.onError = reported.add;
        addTearDown(() => FlutterError.onError = previous);
      });

      ThemeSettingsNotifier notifier() =>
          container.read(themeSettingsProvider.notifier);

      Future<void> settle() => Future<void>.delayed(Duration.zero);

      /// Finishes the oldest save not finished yet (saves start in order,
      /// each after the previous one), with [error] if given.
      Future<void> finishNext({Object? error}) async {
        await settle();
        final gate = repo.calls.firstWhere((c) => !c.isCompleted);
        error == null ? gate.complete() : gate.completeError(error);
      }

      test('an earlier failure does not undo a later save', () async {
        final first = notifier().setAccent(AccentKey.rose);
        final second = notifier().setBrightness(Brightness.dark);
        await finishNext(error: StateError('first fails'));
        await finishNext();
        await Future.wait([first, second]);
        await settle();

        final settings = container.read(themeSettingsProvider);
        expect(settings.accent, AccentKey.rose);
        expect(settings.brightness, Brightness.dark);
        expect(reported, hasLength(1));
      });

      test(
        'saves finishing in reverse order leave the latest choice',
        () async {
          final first = notifier().setAccent(AccentKey.rose);
          final second = notifier().setBrightness(Brightness.dark);

          // Always finish the most recent pending save first.
          for (var round = 0; round < 5; round++) {
            await settle();
            final pending = repo.calls.where((c) => !c.isCompleted);
            if (pending.isEmpty) break;
            pending.last.complete();
          }
          await Future.wait([first, second]);
          await settle();

          final saved = (await repo.watchHero().first)!;
          expect((saved.accent, saved.theme), (AccentKey.rose, ThemeKey.dark));
          final settings = container.read(themeSettingsProvider);
          expect(settings.accent, AccentKey.rose);
          expect(settings.brightness, Brightness.dark);
        },
      );

      test('when both fail the saved values come back', () async {
        final first = notifier().setAccent(AccentKey.rose);
        final second = notifier().setBrightness(Brightness.dark);
        await finishNext(error: StateError('first fails'));
        await finishNext(error: StateError('second fails'));
        await Future.wait([first, second]);
        await settle();

        final settings = container.read(themeSettingsProvider);
        expect(settings.accent, AccentKey.terracotta);
        expect(settings.brightness, Brightness.light);
        expect(reported, hasLength(2));
      });

      test('a hero change during a save does not undo the choice', () async {
        final saving = notifier().setAccent(AccentKey.rose);
        final habit = await repo.createHabit(
          heroId: (await repo.watchHero().first)!.id,
          name: 'Read',
          icon: 'book',
          difficulty: Difficulty.easy,
          frequency: Frequency.daily,
          hue: HabitHue.teal,
          now: _now,
        );
        await repo.completeHabit(habit.id, _now);
        await settle();

        expect(container.read(themeSettingsProvider).accent, AccentKey.rose);

        await finishNext();
        await saving;
        await settle();
        expect(container.read(themeSettingsProvider).accent, AccentKey.rose);
      });

      test(
        'a save that fails after the container is gone is reported',
        () async {
          final saving = notifier().setAccent(AccentKey.rose);
          await settle();
          container.dispose();

          repo.calls.single.completeError(StateError('late failure'));
          await saving;

          expect(reported, hasLength(1));
          expect(
            reported.single.exception,
            isA<SanitizedError>().having((e) => e.type, 'type', StateError),
          );
        },
      );
    });

    test('ThemeSettings has value equality', () {
      const a = ThemeSettings(
        brightness: Brightness.light,
        accent: AccentKey.terracotta,
      );
      const b = ThemeSettings(
        brightness: Brightness.light,
        accent: AccentKey.terracotta,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}

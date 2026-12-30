import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/habit_name.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/habit_form.dart';
import 'package:levelup/state/habit_providers.dart';

final _now = DateTime(2026, 12, 17, 9);
const _fallback = 'New habit';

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

  Future<Habit> addHabit({String name = 'Read'}) => repo.createHabit(
    heroId: hero.id,
    name: name,
    icon: 'book',
    difficulty: Difficulty.easy,
    frequency: Frequency.x3,
    hue: HabitHue.blue,
    now: _now,
  );

  /// Lets the habit stream providers emit, so the form can read the habit.
  Future<void> settle() async {
    container.listen(allHabitsProvider, (_, _) {});
    container.listen(heroProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  HabitFormController form([String? habitId]) {
    final provider = habitFormControllerProvider(habitId);
    container.listen(provider, (_, _) {});
    return container.read(provider.notifier);
  }

  HabitFormState stateOf([String? habitId]) =>
      container.read(habitFormControllerProvider(habitId));

  Future<List<Habit>> savedHabits() =>
      repo.watchHabits(includeArchived: true).first;
}

/// Runs [body] collecting what is reported to [FlutterError].
Future<List<FlutterErrorDetails>> _reported(
  Future<void> Function() body,
) async {
  final reported = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = reported.add;
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return reported;
}

void main() {
  group('a new habit', () {
    test('starts with the default values', () async {
      final h = _Harness();
      await h.seedHero();
      h.form();

      final state = h.stateOf();

      expect(state.isEditing, isFalse);
      expect(state.draft.name, '');
      expect(state.draft.icon, 'target');
      expect(state.draft.difficulty, Difficulty.medium);
      expect(state.draft.frequency, Frequency.daily);
      expect(state.draft.hue, HabitHue.teal);
      expect(state.hasChanges, isFalse);
      expect(state.showsFrequencyNote, isFalse);
      expect(state.saving, isFalse);
    });

    test('each setter changes only its field', () async {
      final h = _Harness();
      await h.seedHero();
      final form = h.form();

      form.setName('Run');
      form.setIcon('run');
      form.setDifficulty(Difficulty.hard);
      form.setFrequency(Frequency.x2);
      form.setHue(HabitHue.green);

      final draft = h.stateOf().draft;
      expect(draft.name, 'Run');
      expect(draft.icon, 'run');
      expect(draft.difficulty, Difficulty.hard);
      expect(draft.frequency, Frequency.x2);
      expect(draft.hue, HabitHue.green);
      expect(h.stateOf().hasChanges, isTrue);
    });

    test('has no changes again once a value goes back to the start', () async {
      final h = _Harness();
      await h.seedHero();
      final form = h.form();

      form.setHue(HabitHue.gold);
      form.setHue(HabitHue.teal);

      expect(h.stateOf().hasChanges, isFalse);
    });

    test('does not show the frequency note, even if it changes', () async {
      final h = _Harness();
      await h.seedHero();
      final form = h.form();

      form.setFrequency(Frequency.x3);

      expect(h.stateOf().showsFrequencyNote, isFalse);
    });

    test('save creates the habit for the hero and returns true', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();
      form.setName('Run');
      form.setIcon('run');
      form.setDifficulty(Difficulty.hard);
      form.setFrequency(Frequency.x5);
      form.setHue(HabitHue.gold);

      final saved = await form.save(fallbackName: _fallback);

      expect(saved, isTrue);
      final habit = (await h.savedHabits()).single;
      expect(habit.name, 'Run');
      expect(habit.icon, 'run');
      expect(habit.difficulty, Difficulty.hard);
      expect(habit.frequency, Frequency.x5);
      expect(habit.hue, HabitHue.gold);
      expect(habit.createdAt.isAtSameMomentAs(_now), isTrue);
      expect(habit.totalCompletions, 0);
      expect(h.stateOf().saving, isFalse);
    });

    test('save uses the fallback name when the name is empty', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();
      form.setName('   ');

      await form.save(fallbackName: _fallback);

      expect((await h.savedHabits()).single.name, _fallback);
    });

    test('save trims the name and cuts it to the maximum length', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();
      form.setName('  ${'a' * (maxHabitNameLength + 10)}  ');

      await form.save(fallbackName: _fallback);

      expect((await h.savedHabits()).single.name, 'a' * maxHabitNameLength);
    });

    test('changes made while a save is running are ignored', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();
      form.setName('Run');

      final saving = form.save(fallbackName: _fallback);
      form.setName('Other');
      form.setHue(HabitHue.gold);
      form.setIcon('run');
      form.setDifficulty(Difficulty.hard);
      form.setFrequency(Frequency.x2);

      final draft = h.stateOf().draft;
      expect(draft.name, 'Run');
      expect(draft.hue, HabitHue.teal);
      expect(draft.icon, 'target');
      expect(draft.difficulty, Difficulty.medium);
      expect(draft.frequency, Frequency.daily);
      expect(await saving, isTrue);
      expect((await h.savedHabits()).single.name, 'Run');
    });

    test('the form accepts changes again after a failed save', () async {
      final h = _Harness();
      await h.settle();
      final form = h.form();
      await _reported(() async {
        await form.save(fallbackName: _fallback);
      });

      form.setName('Run');

      expect(h.stateOf().draft.name, 'Run');
    });

    test('a second save while the first is running is ignored', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();

      final first = form.save(fallbackName: _fallback);
      final second = form.save(fallbackName: _fallback);

      expect(await second, isFalse);
      expect(await first, isTrue);
      expect(await h.savedHabits(), hasLength(1));
    });

    test('save without a hero reports the error and returns false', () async {
      final h = _Harness();
      await h.settle();
      final form = h.form();
      var saved = true;

      final reported = await _reported(() async {
        saved = await form.save(fallbackName: _fallback);
      });

      expect(saved, isFalse);
      expect(reported, hasLength(1));
      expect(h.stateOf().saving, isFalse);
      expect(await h.savedHabits(), isEmpty);
      expect(
        h.container.read(errorNoticeProvider)?.notice,
        ErrorNotice.habitSave,
      );
    });
  });

  group('an existing habit', () {
    test('starts from the saved values, with no changes', () async {
      final h = _Harness();
      await h.seedHero();
      final habit = await h.addHabit(name: 'Read');
      await h.settle();
      h.form(habit.id);

      final state = h.stateOf(habit.id);

      expect(state.isEditing, isTrue);
      expect(state.draft.name, 'Read');
      expect(state.draft.icon, 'book');
      expect(state.draft.difficulty, Difficulty.easy);
      expect(state.draft.frequency, Frequency.x3);
      expect(state.draft.hue, HabitHue.blue);
      expect(state.hasChanges, isFalse);
    });

    test('shows the frequency note only while the frequency differs', () async {
      final h = _Harness();
      await h.seedHero();
      final habit = await h.addHabit();
      await h.settle();
      final form = h.form(habit.id);

      form.setFrequency(Frequency.daily);
      expect(h.stateOf(habit.id).showsFrequencyNote, isTrue);

      form.setFrequency(Frequency.x3);
      expect(h.stateOf(habit.id).showsFrequencyNote, isFalse);
    });

    test('does not show the frequency note for other changes', () async {
      final h = _Harness();
      await h.seedHero();
      final habit = await h.addHabit();
      await h.settle();
      final form = h.form(habit.id);

      form.setName('Other');
      form.setHue(HabitHue.gold);

      expect(h.stateOf(habit.id).showsFrequencyNote, isFalse);
    });

    test('save keeps the id and the history', () async {
      final h = _Harness();
      await h.seedHero();
      final habit = await h.addHabit();
      await h.repo.completeHabit(habit.id, _now);
      await h.settle();
      final form = h.form(habit.id);
      form.setName('Study');
      form.setDifficulty(Difficulty.hard);

      final saved = await form.save(fallbackName: _fallback);

      expect(saved, isTrue);
      final stored = (await h.savedHabits()).single;
      expect(stored.id, habit.id);
      expect(stored.name, 'Study');
      expect(stored.difficulty, Difficulty.hard);
      expect(stored.totalCompletions, 1);
      expect(stored.createdAt, habit.createdAt);
    });

    test('save with an empty name uses the fallback name', () async {
      final h = _Harness();
      await h.seedHero();
      final habit = await h.addHabit();
      await h.settle();
      final form = h.form(habit.id);
      form.setName('');

      await form.save(fallbackName: _fallback);

      expect((await h.savedHabits()).single.name, _fallback);
    });

    test('save of a habit that is gone reports it and returns false', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form('nope');
      var saved = true;

      final reported = await _reported(() async {
        saved = await form.save(fallbackName: _fallback);
      });

      expect(saved, isFalse);
      expect(reported, hasLength(1));
      expect(h.stateOf('nope').saving, isFalse);
    });
  });

  group('HabitDraft', () {
    test('copyWith changes only what it is given', () {
      const draft = HabitDraft.initial;

      final changed = draft.copyWith(name: 'Run');

      expect(changed.name, 'Run');
      expect(changed.icon, draft.icon);
      expect(changed.difficulty, draft.difficulty);
      expect(changed.frequency, draft.frequency);
      expect(changed.hue, draft.hue);
      expect(draft.name, '');
    });

    test('two drafts with the same values are equal', () {
      expect(
        HabitDraft.initial.copyWith(name: 'a'),
        HabitDraft.initial.copyWith(name: 'a'),
      );
      expect(
        HabitDraft.initial.copyWith(name: 'a').hashCode,
        HabitDraft.initial.copyWith(name: 'a').hashCode,
      );
      expect(
        HabitDraft.initial.copyWith(name: 'a') ==
            HabitDraft.initial.copyWith(name: 'b'),
        isFalse,
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/results.dart';

/// Behaviour every [GameRepository] must have, whatever stores the data.
///
/// [create] must return a fresh, empty repository on every call and register
/// its own cleanup (for example with `addTearDown`).
///
/// Dates are built in the local zone on purpose: the game rules work on local
/// calendar days. 2026-03-02 is a Monday; the dates stay clear of daylight
/// saving changes.
void runGameRepositoryContract(Future<GameRepository> Function() create) {
  late GameRepository repo;

  setUp(() async => repo = await create());

  Future<T> next<T>(Stream<T> stream, bool Function(T) when) =>
      stream.firstWhere(when).timeout(const Duration(seconds: 5));

  Future<GameHero> newHero({DateTime? now}) => repo.createHero(
    avatarMode: AvatarMode.initial,
    accent: AccentKey.terracotta,
    theme: ThemeKey.light,
    now: now ?? _monday,
  );

  Future<Habit> newHabit(
    GameHero hero, {
    Difficulty difficulty = Difficulty.medium,
    Frequency frequency = Frequency.daily,
    DateTime? now,
  }) => repo.createHabit(
    heroId: hero.id,
    name: 'Read',
    icon: 'book',
    difficulty: difficulty,
    frequency: frequency,
    hue: HabitHue.teal,
    now: now ?? _monday,
  );

  Future<Completed> complete(Habit habit, DateTime now) async {
    final result = await repo.completeHabit(habit.id, now);
    expect(result, isA<Completed>(), reason: 'completing on $now');
    return result as Completed;
  }

  group('reminder settings', () {
    test('are disabled until saved', () async {
      expect(await repo.watchReminderSettings().first, ReminderSettings.off);
    });

    test('keep the latest choice', () async {
      await repo.updateReminderSettings(enabled: true, now: _monday);

      expect(
        await repo.watchReminderSettings().first,
        const ReminderSettings(enabled: true),
      );

      await repo.updateReminderSettings(enabled: false, now: _monday);

      expect(await repo.watchReminderSettings().first, ReminderSettings.off);
    });

    test('emit again after a change', () async {
      final later = next(repo.watchReminderSettings(), (s) => s.enabled);

      await repo.updateReminderSettings(enabled: true, now: _monday);

      expect((await later).enabled, isTrue);
    });

    test('can be saved before there is a hero', () async {
      await repo.updateReminderSettings(enabled: true, now: _monday);

      expect(await repo.watchHero().first, isNull);
    });
  });

  group('createHeroWithHabits', () {
    const drafts = <NewHabit>[
      (
        name: 'Allenamento',
        icon: 'gym',
        difficulty: Difficulty.hard,
        frequency: Frequency.x3,
        hue: HabitHue.red,
      ),
      (
        name: 'Lettura',
        icon: 'book',
        difficulty: Difficulty.easy,
        frequency: Frequency.daily,
        hue: HabitHue.blue,
      ),
      (
        name: 'Meditazione',
        icon: 'yoga',
        difficulty: Difficulty.easy,
        frequency: Frequency.daily,
        hue: HabitHue.green,
      ),
    ];

    Future<GameHero> register({
      List<NewHabit> habits = drafts,
      String? name = 'Ada',
    }) => repo.createHeroWithHabits(
      name: name,
      avatarMode: AvatarMode.icon,
      avatarIcon: 'rocket',
      accent: AccentKey.sage,
      heroClass: HeroClass.monk,
      theme: ThemeKey.dark,
      now: _monday,
      habits: habits,
    );

    test('stores a level 1 hero with the given look', () async {
      final hero = await register();

      expect(hero.id, isNotEmpty);
      expect(hero.userId, isNull);
      expect((hero.level, hero.exp, hero.rewardPoints), (1, 0, 0));
      expect(
        (hero.name, hero.avatarMode, hero.avatarIcon),
        ('Ada', AvatarMode.icon, 'rocket'),
      );
      expect(
        (hero.accent, hero.heroClass, hero.theme),
        (AccentKey.sage, HeroClass.monk, ThemeKey.dark),
      );
      expect(await repo.watchHero().first, hero);
    });

    test('stores the habits in the given order, with no history', () async {
      await register();

      final habits = await repo.watchHabits().first;

      expect(habits.map((h) => h.name), [
        'Allenamento',
        'Lettura',
        'Meditazione',
      ]);
      expect(
        (habits.first.icon, habits.first.difficulty, habits.first.frequency),
        ('gym', Difficulty.hard, Frequency.x3),
      );
      expect(habits.first.hue, HabitHue.red);
      expect(habits.map((h) => h.streak + h.totalCompletions), [0, 0, 0]);
      expect(habits.map((h) => h.id).toSet(), hasLength(3));
    });

    test('spaces the creation instants by 1 ms, the last one at now', () async {
      await register();

      final habits = await repo.watchHabits().first;
      final now = _monday.toUtc();

      expect(habits.map((h) => h.createdAt), [
        now.subtract(const Duration(milliseconds: 2)),
        now.subtract(const Duration(milliseconds: 1)),
        now,
      ]);
    });

    test('accepts an empty habit list', () async {
      final hero = await register(habits: const []);

      expect(await repo.watchHero().first, hero);
      expect(await repo.watchHabits().first, isEmpty);
    });

    test('fails when a hero already exists and writes nothing', () async {
      final existing = await newHero();

      await expectLater(register(), throwsA(isA<HeroAlreadyExistsException>()));

      expect(await repo.watchHero().first, existing);
      expect(await repo.watchHabits().first, isEmpty);
    });

    test('of two concurrent calls only one writes', () async {
      final first = register(name: 'Ada');
      final second = register(name: 'Bob');

      await expectLater(second, throwsA(isA<HeroAlreadyExistsException>()));
      expect((await first).name, 'Ada');
      expect(await repo.watchHabits().first, hasLength(3));
    });

    test('the streams follow', () async {
      final hero = next(repo.watchHero(), (h) => h != null);
      final habits = next(repo.watchHabits(), (h) => h.length == 3);

      await register();

      expect((await hero)?.name, 'Ada');
      expect(await habits, hasLength(3));
    });
  });

  group('hero', () {
    test('streams null while no hero exists', () async {
      expect(await repo.watchHero().first, isNull);
    });

    test('createHero stores a level 1 hero and streams it', () async {
      final hero = await repo.createHero(
        name: 'Ada',
        avatarMode: AvatarMode.icon,
        avatarIcon: 'sword',
        accent: AccentKey.sage,
        heroClass: HeroClass.monk,
        theme: ThemeKey.dark,
        now: _monday,
      );

      expect(hero.id, isNotEmpty);
      expect(hero.userId, isNull);
      expect((hero.level, hero.exp, hero.rewardPoints), (1, 0, 0));
      expect(hero.name, 'Ada');
      expect(hero.heroClass, HeroClass.monk);
      expect(await repo.watchHero().first, hero);
    });

    test('the stream follows later changes', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      final updated = next(repo.watchHero(), (h) => h?.exp == 20);

      await complete(habit, _monday);

      expect((await updated)?.exp, 20);
    });

    group('updateHeroProfile', () {
      test('changes name and avatar and streams the saved hero', () async {
        final hero = await newHero();

        final saved = await repo.updateHeroProfile(
          heroId: hero.id,
          name: 'Grace',
          avatarMode: AvatarMode.icon,
          avatarIcon: 'star',
          now: _monday,
        );

        expect(
          (saved.name, saved.avatarMode, saved.avatarIcon),
          ('Grace', AvatarMode.icon, 'star'),
        );
        expect(await repo.watchHero().first, saved);
      });

      test('can clear the name and the icon, keeping the rest', () async {
        final hero = await newHero();
        final habit = await newHabit(hero);
        await complete(habit, _monday);
        final before = (await repo.watchHero().first)!;

        final saved = await repo.updateHeroProfile(
          heroId: hero.id,
          avatarMode: AvatarMode.initial,
          now: _monday,
        );

        expect((saved.name, saved.avatarIcon), (null, null));
        expect(
          (saved.level, saved.exp, saved.accent, saved.heroClass),
          (before.level, before.exp, before.accent, before.heroClass),
        );
      });

      test('throws for an unknown hero', () async {
        await expectLater(
          repo.updateHeroProfile(
            heroId: 'nobody',
            avatarMode: AvatarMode.initial,
            now: _monday,
          ),
          throwsA(isA<EntityNotFoundException>()),
        );
      });
    });

    group('language', () {
      test('follows the device until one is chosen', () async {
        expect(await repo.watchLanguage().first, isNull);
      });

      test('saves the choice and can go back to the device', () async {
        final chosen = next(repo.watchLanguage(), (l) => l == AppLanguage.en);
        await repo.updateLanguage(AppLanguage.en, now: _monday);
        expect(await chosen, AppLanguage.en);

        await repo.updateLanguage(null, now: _monday);

        expect(await repo.watchLanguage().first, isNull);
      });
    });

    group('updateHeroAppearance', () {
      test('changes accent and theme and streams the saved hero', () async {
        final hero = await newHero();

        final saved = await repo.updateHeroAppearance(
          heroId: hero.id,
          accent: AccentKey.rose,
          theme: ThemeKey.dark,
          now: _monday,
        );

        expect((saved.accent, saved.theme), (AccentKey.rose, ThemeKey.dark));
        expect(await repo.watchHero().first, saved);
      });

      test('keeps the progress and the other fields', () async {
        final hero = await newHero();
        final habit = await newHabit(hero);
        await complete(habit, _monday);
        final before = (await repo.watchHero().first)!;

        final saved = await repo.updateHeroAppearance(
          heroId: hero.id,
          accent: AccentKey.sage,
          theme: ThemeKey.dark,
          now: _monday,
        );

        expect(
          saved,
          before.copyWith(accent: AccentKey.sage, theme: ThemeKey.dark),
        );
      });

      test('the stream follows the change', () async {
        final hero = await newHero();
        final changed = next(
          repo.watchHero(),
          (h) => h?.accent == AccentKey.amber,
        );

        await repo.updateHeroAppearance(
          heroId: hero.id,
          accent: AccentKey.amber,
          theme: ThemeKey.light,
          now: _monday,
        );

        expect((await changed)?.accent, AccentKey.amber);
      });

      test('fails for an unknown hero', () async {
        expect(
          repo.updateHeroAppearance(
            heroId: 'missing',
            accent: AccentKey.rose,
            theme: ThemeKey.dark,
            now: _monday,
          ),
          throwsA(isA<EntityNotFoundException>()),
        );
      });
    });
  });

  group('habits', () {
    test('createHabit starts clean and streams the new habit', () async {
      final hero = await newHero();

      final habit = await newHabit(hero, now: _monday);

      expect(
        (habit.streak, habit.bestStreak, habit.totalCompletions),
        (0, 0, 0),
      );
      expect(habit.archived, isFalse);
      expect(habit.createdAt, _monday.toUtc());
      expect(habit.createdAt.isUtc, isTrue);
      expect(await repo.watchHabits().first, [habit]);
    });

    test('habits stream by creation instant, then by id', () async {
      final hero = await newHero();
      final later = await newHabit(
        hero,
        now: _monday.add(const Duration(minutes: 5)),
      );
      final earlier = await newHabit(
        hero,
        now: _monday.subtract(const Duration(minutes: 5)),
      );
      final tieA = await newHabit(hero, now: _monday);
      final tieB = await newHabit(hero, now: _monday);

      final ties = [tieA, tieB]..sort((a, b) => a.id.compareTo(b.id));

      expect(await repo.watchHabits().first, [earlier, ...ties, later]);
    });

    test('the hero is the earliest created, then by id', () async {
      await newHero(now: _monday.add(const Duration(days: 1)));
      final early = await newHero(now: _monday);

      expect(await repo.watchHero().first, early);
    });

    test('createHabit fails for an unknown hero', () async {
      await expectLater(
        repo.createHabit(
          heroId: 'nobody',
          name: 'x',
          icon: 'book',
          difficulty: Difficulty.easy,
          frequency: Frequency.daily,
          hue: HabitHue.red,
          now: _monday,
        ),
        throwsA(isA<EntityNotFoundException>()),
      );
    });

    test('archived habits only show when asked for', () async {
      final hero = await newHero();
      final kept = await newHabit(hero);
      final gone = await newHabit(
        hero,
        now: _monday.add(const Duration(minutes: 1)),
      );

      await repo.archiveHabit(gone.id, _monday);

      expect(await repo.watchHabits().first, [kept]);
      final all = await repo.watchHabits(includeArchived: true).first;
      expect(all.map((h) => h.id), [kept.id, gone.id]);
      expect(all.last.archived, isTrue);
    });

    test('archiveHabit fails for an unknown habit', () async {
      await expectLater(
        repo.archiveHabit('nope', _monday),
        throwsA(isA<EntityNotFoundException>()),
      );
    });

    test('unarchiveHabit brings the habit back with its history', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      final done = await complete(habit, _monday);
      await repo.archiveHabit(habit.id, _monday);

      await repo.unarchiveHabit(habit.id, _monday);

      final active = await repo.watchHabits().first;
      expect(active.map((h) => h.id), [habit.id]);
      expect(active.single.archived, isFalse);
      expect(active.single.totalCompletions, done.habit.totalCompletions);
      expect(await repo.watchCompletionsOn(_monday).first, hasLength(1));
    });

    test('a restored habit can be completed again', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await repo.archiveHabit(habit.id, _monday);
      await repo.unarchiveHabit(habit.id, _monday);

      final result = await repo.completeHabit(habit.id, _monday);

      expect(result, isA<Completed>());
    });

    test(
      'a restored habit does not keep a streak that expired meanwhile',
      () async {
        final hero = await newHero();
        final habit = await newHabit(hero);
        await complete(habit, _monday);
        await repo.archiveHabit(habit.id, _monday);

        await repo.unarchiveHabit(
          habit.id,
          _monday.add(const Duration(days: 5)),
        );

        final restored = (await repo.watchHabits().first).single;
        expect(restored.streak, 0);
        expect(restored.totalCompletions, 1);
      },
    );

    test('unarchiveHabit on an active habit changes nothing', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);

      await repo.unarchiveHabit(habit.id, _monday);

      expect(await repo.watchHabits().first, [habit]);
    });

    test('unarchiveHabit fails for an unknown habit', () async {
      await expectLater(
        repo.unarchiveHabit('nope', _monday),
        throwsA(isA<EntityNotFoundException>()),
      );
    });

    group('updateHabit', () {
      Future<Habit> edit(Habit habit) => repo.updateHabit(
        habitId: habit.id,
        name: 'Run',
        icon: 'run',
        difficulty: Difficulty.hard,
        frequency: Frequency.x3,
        hue: HabitHue.gold,
        now: _monday,
      );

      test('changes the editable fields and keeps the rest', () async {
        final hero = await newHero();
        final habit = await newHabit(hero);
        final done = await complete(habit, _monday);

        final updated = await edit(habit);

        expect(updated.name, 'Run');
        expect(updated.icon, 'run');
        expect(updated.difficulty, Difficulty.hard);
        expect(updated.frequency, Frequency.x3);
        expect(updated.hue, HabitHue.gold);
        expect(updated.exp, Difficulty.hard.exp);
        expect(updated.id, habit.id);
        expect(updated.createdAt, habit.createdAt);
        expect(updated.streak, done.habit.streak);
        expect(updated.bestStreak, done.habit.bestStreak);
        expect(updated.totalCompletions, done.habit.totalCompletions);
        expect(updated.archived, isFalse);
      });

      test('streams the edited habit', () async {
        final hero = await newHero();
        final habit = await newHabit(hero);

        final updated = await edit(habit);

        expect(await repo.watchHabits().first, [updated]);
      });

      test('leaves the recorded completions as they were', () async {
        final hero = await newHero();
        final habit = await newHabit(hero);
        await complete(habit, _monday);
        final before = await repo.watchCompletionsOn(_monday).first;

        await edit(habit);

        expect(await repo.watchCompletionsOn(_monday).first, before);
        expect(before.single.exp, Difficulty.medium.exp);
        expect(before.single.frequency, Frequency.daily);
      });

      test('keeps an archived habit archived', () async {
        final hero = await newHero();
        final habit = await newHabit(hero);
        await repo.archiveHabit(habit.id, _monday);

        final updated = await edit(habit);

        expect(updated.archived, isTrue);
        expect(
          (await repo.watchHabits(includeArchived: true).first).single,
          updated,
        );
      });

      test('fails for an unknown habit', () async {
        await expectLater(
          repo.updateHabit(
            habitId: 'nope',
            name: 'Run',
            icon: 'run',
            difficulty: Difficulty.easy,
            frequency: Frequency.daily,
            hue: HabitHue.teal,
            now: _monday,
          ),
          throwsA(isA<EntityNotFoundException>()),
        );
      });
    });
  });

  group('completeHabit', () {
    test('rewards EXP and records the completion', () async {
      final hero = await newHero();
      final habit = await newHabit(hero, difficulty: Difficulty.hard);

      final done = await complete(habit, _monday);

      expect(done.hero.exp, 40);
      expect(done.habit.streak, 1);
      expect(done.habit.totalCompletions, 1);
      expect(done.completion.at, _monday.toUtc());
      expect(done.completion.at.isUtc, isTrue);
      expect(done.completion.frequency, Frequency.daily);
      expect(await repo.watchHero().first, done.hero);
      expect(await repo.watchHabits().first, [done.habit]);
      final stored = await repo.completionsBetween(
        habit.id,
        _monday.subtract(const Duration(days: 1)),
        _monday.add(const Duration(days: 1)),
      );
      expect(stored, [done.completion]);
    });

    test('a second completion on the same day changes nothing', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await complete(habit, _monday);

      final again = await repo.completeHabit(
        habit.id,
        _monday.add(const Duration(hours: 5)),
      );

      expect(again, isA<AlreadyDoneToday>());
      expect((await repo.watchHero().first)?.exp, 20);
      expect((await repo.watchHabits().first).single.totalCompletions, 1);
      expect(await repo.watchCompletionsOn(_monday).first, hasLength(1));
    });

    test(
      'an earlier clock reading the same day sees the later completion',
      () async {
        final hero = await newHero();
        final habit = await newHabit(hero);
        await complete(habit, DateTime(2026, 3, 2, 18));

        final again = await repo.completeHabit(
          habit.id,
          DateTime(2026, 3, 2, 17),
        );

        expect(again, isA<AlreadyDoneToday>());
        expect((await repo.watchHero().first)?.exp, 20);
        expect(await repo.watchCompletionsOn(_monday).first, hasLength(1));
      },
    );

    test(
      'an archived habit cannot be completed and nothing is written',
      () async {
        final hero = await newHero();
        final habit = await newHabit(hero);
        await repo.archiveHabit(habit.id, _monday);

        final result = await repo.completeHabit(habit.id, _monday);

        expect(result, isA<HabitArchived>());
        expect((await repo.watchHero().first)?.exp, 0);
        expect(await repo.watchCompletionsOn(_monday).first, isEmpty);
      },
    );

    test('fails for an unknown habit', () async {
      await expectLater(
        repo.completeHabit('nope', _monday),
        throwsA(isA<EntityNotFoundException>()),
      );
    });

    test('levels up as many times as needed', () async {
      final hero = await newHero();
      final habit = await newHabit(hero, difficulty: Difficulty.hard);

      for (var day = 0; day < 3; day++) {
        await complete(habit, _monday.add(Duration(days: day)));
      }

      final after = await repo.watchHero().first;
      expect((after?.level, after?.exp, after?.rewardPoints), (2, 20, 5));
    });

    test(
      'keeps a daily streak across many days, then resets after a gap',
      () async {
        final hero = await newHero();
        final habit = await newHabit(hero);

        Completed? last;
        for (var day = 0; day < 10; day++) {
          last = await complete(habit, _monday.add(Duration(days: day)));
        }
        expect(last?.habit.streak, 10);

        final afterGap = await complete(
          habit,
          _monday.add(const Duration(days: 12)),
        );

        expect(afterGap.habit.streak, 1);
        expect(afterGap.habit.bestStreak, 10);
        expect(afterGap.habit.totalCompletions, 11);
      },
    );

    test('judges an xN streak week by week from the history', () async {
      final hero = await newHero();
      final habit = await newHabit(hero, frequency: Frequency.x3);
      for (final day in [0, 2, 4]) {
        await complete(habit, _monday.add(Duration(days: day)));
      }

      final nextWeek = await complete(
        habit,
        _monday.add(const Duration(days: 8)),
      );
      expect(nextWeek.habit.streak, 4);

      final afterSkippedWeek = await complete(
        habit,
        _monday.add(const Duration(days: 23)),
      );
      expect(afterSkippedWeek.habit.streak, 1);
      expect(afterSkippedWeek.habit.bestStreak, 4);
    });

    test('stores the habit frequency on the completion', () async {
      final hero = await newHero();
      final habit = await newHabit(hero, frequency: Frequency.x2);

      final done = await complete(habit, _monday);

      expect(done.completion.frequency, Frequency.x2);
    });
  });

  group('completion queries', () {
    test(
      'watchCompletionsOn holds only the local day, edges included',
      () async {
        final hero = await newHero();
        final a = await newHabit(hero);
        final b = await newHabit(hero);
        final lateYesterday = DateTime(2026, 3, 1, 23, 59, 59, 999);
        final midnight = DateTime(2026, 3, 2);
        final lateToday = DateTime(2026, 3, 2, 23, 59, 59, 999);
        final tomorrow = DateTime(2026, 3, 3);
        await complete(a, lateYesterday);
        final first = await complete(a, midnight);
        final second = await complete(b, lateToday);
        await complete(b, tomorrow);

        final today = await repo
            .watchCompletionsOn(DateTime(2026, 3, 2, 12))
            .first;

        expect(today, [first.completion, second.completion]);
      },
    );

    test('watchCompletionsBetween is from-inclusive, to-exclusive', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      final d0 = await complete(habit, _monday);
      final d1 = await complete(habit, _monday.add(const Duration(days: 1)));
      await complete(habit, _monday.add(const Duration(days: 2)));

      final range = await repo
          .watchCompletionsBetween(
            _monday,
            _monday.add(const Duration(days: 2)),
          )
          .first;

      expect(range, [d0.completion, d1.completion]);
    });

    test('completionsBetween only returns the given habit', () async {
      final hero = await newHero();
      final a = await newHabit(hero);
      final b = await newHabit(hero);
      final doneA = await complete(a, _monday);
      await complete(b, _monday);

      final found = await repo.completionsBetween(
        a.id,
        _monday.subtract(const Duration(hours: 1)),
        _monday.add(const Duration(days: 1)),
      );

      expect(found, [doneA.completion]);
    });

    test('many completions at one instant keep a stable order by id', () async {
      final hero = await newHero();
      final done = <Completion>[];
      for (var i = 0; i < 40; i++) {
        final habit = await newHabit(hero);
        done.add((await complete(habit, _monday)).completion);
      }
      done.sort((a, b) => a.id.compareTo(b.id));

      final today = await repo.watchCompletionsOn(_monday).first;

      expect(today, done);
    });

    test('a daily streak survives the spring DST change', () async {
      final hero = await newHero();
      final habit = await newHabit(hero, now: DateTime(2026, 3, 27, 9));

      Completed? last;
      for (final day in [27, 28, 29, 30]) {
        last = await complete(habit, DateTime(2026, 3, day, 20));
      }

      expect(last?.habit.streak, 4);
    }, skip: _hasDst ? false : _needsDst);

    test('watchCompletionCount counts every completion ever made', () async {
      final hero = await newHero();
      final a = await newHabit(hero);
      final b = await newHabit(hero);
      expect(await repo.watchCompletionCount().first, 0);

      await complete(a, _monday);
      await complete(a, DateTime(2026, 3, 3, 9));
      await complete(b, DateTime(2026, 4, 20, 9));

      expect(await repo.watchCompletionCount().first, 3);
    });

    test('watchCompletionCount keeps the count of an archived habit', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await complete(habit, _monday);

      await repo.archiveHabit(habit.id, _monday);

      expect(await repo.watchCompletionCount().first, 1);
    });

    test('the completion count updates when a habit is completed', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      final seen = next(repo.watchCompletionCount(), (n) => n == 1);

      await complete(habit, _monday);

      expect(await seen, 1);
    });

    test('the today stream updates when a habit is completed', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      final seen = next(repo.watchCompletionsOn(_monday), (l) => l.isNotEmpty);

      final done = await complete(habit, _monday);

      expect(await seen, [done.completion]);
    });
  });

  group('refreshStreaks', () {
    final tuesday = _monday.add(const Duration(days: 1));
    final wednesday = _monday.add(const Duration(days: 2));
    final thursday = _monday.add(const Duration(days: 3));

    Future<Habit> habitNow(String id) async =>
        (await repo.watchHabits(includeArchived: true).first).singleWhere(
          (h) => h.id == id,
        );

    /// Habit values as streamed, once the stream has been quiet for a while.
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 50));

    test('resets a daily streak when a day was skipped', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await complete(habit, _monday);
      await complete(habit, tuesday);

      await repo.refreshStreaks(thursday);

      expect((await habitNow(habit.id)).streak, 0);
    });

    test('keeps a daily streak alive when it was done yesterday', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await complete(habit, _monday);
      await complete(habit, tuesday);

      await repo.refreshStreaks(wednesday);

      expect((await habitNow(habit.id)).streak, 2);
    });

    test('resets a streak whose last completion is weeks old', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await complete(habit, _monday);

      await repo.refreshStreaks(_monday.add(const Duration(days: 21)));

      expect((await habitNow(habit.id)).streak, 0);
    });

    test('an xN streak at quota survives into the following week', () async {
      final hero = await newHero();
      final habit = await newHabit(hero, frequency: Frequency.x3);
      await complete(habit, _monday);
      await complete(habit, tuesday);
      await complete(habit, wednesday);
      final nextMonday = _monday.add(const Duration(days: 7));

      await repo.refreshStreaks(nextMonday);
      expect((await habitNow(habit.id)).streak, 3);

      await repo.refreshStreaks(nextMonday.add(const Duration(days: 7)));
      expect((await habitNow(habit.id)).streak, 0);
    });

    test('an xN streak under quota resets once the week closes', () async {
      final hero = await newHero();
      final habit = await newHabit(hero, frequency: Frequency.x3);
      await complete(habit, _monday);
      await complete(habit, tuesday);

      await repo.refreshStreaks(_monday.add(const Duration(days: 7)));

      expect((await habitNow(habit.id)).streak, 0);
    });

    test('never touches the best streak, the hero or the history', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await complete(habit, _monday);
      await complete(habit, tuesday);
      final heroBefore = await repo.watchHero().first;
      final historyBefore = await repo
          .watchCompletionsBetween(_monday, thursday)
          .first;

      await repo.refreshStreaks(thursday);

      final after = await habitNow(habit.id);
      expect(
        (after.streak, after.bestStreak, after.totalCompletions),
        (0, 2, 2),
      );
      expect(await repo.watchHero().first, heroBefore);
      expect(
        await repo.watchCompletionsBetween(_monday, thursday).first,
        historyBefore,
      );
    });

    test('resets only the habits whose streak broke', () async {
      final hero = await newHero();
      final lapsed = await newHabit(hero);
      final alive = await newHabit(
        hero,
        now: _monday.add(const Duration(minutes: 1)),
      );
      await complete(lapsed, _monday);
      await complete(alive, _monday);
      await complete(alive, tuesday);
      await complete(alive, wednesday);

      await repo.refreshStreaks(thursday);

      expect((await habitNow(lapsed.id)).streak, 0);
      expect((await habitNow(alive.id)).streak, 3);
    });

    test('is idempotent', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await complete(habit, _monday);

      await repo.refreshStreaks(thursday);
      final once = await repo.watchHabits().first;
      await repo.refreshStreaks(thursday);

      expect(await repo.watchHabits().first, once);
    });

    test('does nothing with no habits', () async {
      await repo.refreshStreaks(thursday);

      expect(await repo.watchHabits().first, isEmpty);
    });

    test('ignores archived habits', () async {
      final hero = await newHero();
      final habit = await newHabit(hero);
      await complete(habit, _monday);
      await repo.archiveHabit(habit.id, tuesday);

      await repo.refreshStreaks(thursday);

      expect((await habitNow(habit.id)).streak, 1);
    });

    test('does not re-emit the habits when nothing changes', () async {
      final hero = await newHero();
      final alive = await newHabit(hero);
      await newHabit(hero); // streak 0: nothing to refresh
      await complete(alive, _monday);
      final emissions = <List<Habit>>[];
      final sub = repo.watchHabits().listen(emissions.add);
      addTearDown(sub.cancel);
      await settle();
      final before = emissions.length;

      await repo.refreshStreaks(tuesday);
      await settle();

      expect(emissions, hasLength(before));
    });

    test('emits the habits once when streaks are reset', () async {
      final hero = await newHero();
      final a = await newHabit(hero);
      final b = await newHabit(hero);
      await complete(a, _monday);
      await complete(b, _monday);
      final emissions = <List<Habit>>[];
      final sub = repo.watchHabits().listen(emissions.add);
      addTearDown(sub.cancel);
      await settle();
      final before = emissions.length;

      await repo.refreshStreaks(thursday);
      await settle();

      expect(emissions, hasLength(before + 1));
      expect(emissions.last.map((h) => h.streak), [0, 0]);
    });
  });

  group('rewards', () {
    test('createReward returns the stored reward', () async {
      final hero = await newHero();

      final reward = await repo.createReward(
        heroId: hero.id,
        name: 'Cinema',
        note: 'Friday',
        tier: RewardTier.large,
        now: _monday,
      );

      expect(reward.id, isNotEmpty);
      expect(
        (reward.name, reward.note, reward.tier),
        ('Cinema', 'Friday', RewardTier.large),
      );
    });

    test('createReward fails for an unknown hero', () async {
      await expectLater(
        repo.createReward(
          heroId: 'nobody',
          name: 'x',
          tier: RewardTier.small,
          now: _monday,
        ),
        throwsA(isA<EntityNotFoundException>()),
      );
    });

    test('redeemReward fails for an unknown reward', () async {
      await expectLater(
        repo.redeemReward('nope', _monday),
        throwsA(isA<EntityNotFoundException>()),
      );
    });

    test(
      'without enough points nothing changes and the reward stays',
      () async {
        final hero = await newHero();
        final reward = await repo.createReward(
          heroId: hero.id,
          name: 'Pizza',
          tier: RewardTier.small,
          now: _monday,
        );

        final result = await repo.redeemReward(reward.id, _monday);

        expect(result, isA<InsufficientPoints>());
        expect((result as InsufficientPoints).missing, RewardTier.small.cost);
        expect((await repo.watchHero().first)?.rewardPoints, 0);
        final retry = await repo.redeemReward(reward.id, _monday);
        expect(retry, isA<InsufficientPoints>(), reason: 'reward still exists');
      },
    );

    test(
      'redeeming pays, returns a receipt and marks the reward redeemed',
      () async {
        final hero = await newHero();
        final habit = await newHabit(hero, difficulty: Difficulty.hard);
        final reward = await repo.createReward(
          heroId: hero.id,
          name: 'Pizza',
          tier: RewardTier.small,
          now: _monday,
        );
        for (var day = 0; day < 5; day++) {
          await complete(habit, _monday.add(Duration(days: day)));
        }
        final before = await repo.watchHero().first;
        expect(before?.rewardPoints, 10);
        final redeemAt = _monday.add(const Duration(days: 5, hours: 3));

        final result = await repo.redeemReward(reward.id, redeemAt);

        expect(result, isA<Redeemed>());
        final redeemed = result as Redeemed;
        expect(redeemed.hero.rewardPoints, 0);
        expect(redeemed.redemption.rewardName, 'Pizza');
        expect(redeemed.redemption.cost, 10);
        expect(redeemed.redemption.levelAt, before?.level);
        expect(redeemed.redemption.at, redeemAt.toUtc());
        expect(await repo.watchHero().first, redeemed.hero);
        await expectLater(
          repo.redeemReward(reward.id, redeemAt),
          throwsA(isA<RewardAlreadyRedeemedException>()),
        );
        expect((await repo.watchHero().first)?.rewardPoints, 0);
      },
    );

    group('editing and deleting a reward', () {
      Future<Reward> newReward(GameHero hero) => repo.createReward(
        heroId: hero.id,
        name: 'Pizza',
        note: 'Friday',
        tier: RewardTier.small,
        now: _monday,
      );

      Future<void> redeemOnePizza(GameHero hero, Reward reward) async {
        final habit = await newHabit(hero, difficulty: Difficulty.hard);
        for (var day = 0; day < 5; day++) {
          await complete(habit, _monday.add(Duration(days: day)));
        }
        await repo.redeemReward(
          reward.id,
          _monday.add(const Duration(days: 6)),
        );
      }

      test(
        'updateReward changes name, note and tier and keeps the id',
        () async {
          final hero = await newHero();
          final reward = await newReward(hero);

          final updated = await repo.updateReward(
            rewardId: reward.id,
            name: 'Cinema',
            note: 'Saturday',
            tier: RewardTier.large,
            now: _monday,
          );

          expect(updated.id, reward.id);
          expect(
            (updated.name, updated.note, updated.tier),
            ('Cinema', 'Saturday', RewardTier.large),
          );
          expect(await repo.watchRewards().first, [updated]);
        },
      );

      test('updateReward with a null note clears the note', () async {
        final hero = await newHero();
        final reward = await newReward(hero);

        final updated = await repo.updateReward(
          rewardId: reward.id,
          name: reward.name,
          tier: reward.tier,
          now: _monday,
        );

        expect(updated.note, isNull);
        expect((await repo.watchRewards().first).single.note, isNull);
      });

      test('updateReward fails for an unknown reward', () async {
        await expectLater(
          repo.updateReward(
            rewardId: 'nope',
            name: 'x',
            tier: RewardTier.small,
            now: _monday,
          ),
          throwsA(isA<EntityNotFoundException>()),
        );
      });

      test(
        'updateReward fails for a redeemed reward and changes nothing',
        () async {
          final hero = await newHero();
          final reward = await newReward(hero);
          await redeemOnePizza(hero, reward);

          await expectLater(
            repo.updateReward(
              rewardId: reward.id,
              name: 'Other',
              tier: RewardTier.large,
              now: _monday,
            ),
            throwsA(isA<RewardAlreadyRedeemedException>()),
          );
          final redemptions = await repo.watchRedemptions().first;
          expect(redemptions.single.rewardName, 'Pizza');
        },
      );

      test('deleteReward removes the reward from the shop', () async {
        final hero = await newHero();
        final reward = await newReward(hero);
        final other = await repo.createReward(
          heroId: hero.id,
          name: 'Libro',
          tier: RewardTier.medium,
          now: _monday,
        );

        await repo.deleteReward(reward.id, _monday);

        expect(await repo.watchRewards().first, [other]);
      });

      test('deleteReward fails for an unknown reward', () async {
        await expectLater(
          repo.deleteReward('nope', _monday),
          throwsA(isA<EntityNotFoundException>()),
        );
      });

      test(
        'deleteReward fails for a redeemed reward and keeps its receipt',
        () async {
          final hero = await newHero();
          final reward = await newReward(hero);
          await redeemOnePizza(hero, reward);

          await expectLater(
            repo.deleteReward(reward.id, _monday),
            throwsA(isA<RewardAlreadyRedeemedException>()),
          );
          expect(await repo.watchRedemptions().first, hasLength(1));
        },
      );
    });

    group('what the sync needs to know', () {
      Future<Reward> newPizza(GameHero hero) => repo.createReward(
        heroId: hero.id,
        name: 'Pizza',
        tier: RewardTier.small,
        now: _monday,
      );

      test('nothing is recorded as deleted at first', () async {
        expect(await repo.deletions(), isEmpty);
      });

      test('deleteReward records what was deleted and when', () async {
        final reward = await newPizza(await newHero());
        final at = _monday.add(const Duration(hours: 2));

        await repo.deleteReward(reward.id, at);

        expect(await repo.deletions(), [
          Deletion(
            entity: DeletedEntity.reward,
            entityId: reward.id,
            deletedAt: at.toUtc(),
          ),
        ]);
      });

      test('lists deletions oldest first, even if the clock moved', () async {
        final hero = await newHero();
        final first = await newPizza(hero);
        final second = await newPizza(hero);

        await repo.deleteReward(first.id, _monday.add(const Duration(days: 1)));
        await repo.deleteReward(second.id, _monday);

        final deleted = await repo.deletions();
        expect(deleted.map((d) => d.entityId), [second.id, first.id]);
      });

      test('a refused deletion records nothing', () async {
        await expectLater(
          repo.deleteReward('nope', _monday),
          throwsA(isA<EntityNotFoundException>()),
        );

        expect(await repo.deletions(), isEmpty);
      });

      test('a receipt knows which reward was redeemed', () async {
        final hero = await newHero();
        final habit = await newHabit(hero, difficulty: Difficulty.hard);
        for (var day = 0; day < 5; day++) {
          await complete(habit, _monday.add(Duration(days: day)));
        }
        final reward = await newPizza(hero);

        await repo.redeemReward(
          reward.id,
          _monday.add(const Duration(days: 6)),
        );

        final receipts = await repo.watchRedemptions().first;
        expect(receipts.single.rewardId, reward.id);
      });
    });

    group('reward streams', () {
      Future<Reward> newReward(
        GameHero hero,
        String name,
        RewardTier tier, {
        DateTime? now,
      }) => repo.createReward(
        heroId: hero.id,
        name: name,
        tier: tier,
        now: now ?? _monday,
      );

      Future<void> earn(GameHero hero, int days) async {
        final habit = await newHabit(hero, difficulty: Difficulty.hard);
        for (var day = 0; day < days; day++) {
          await complete(habit, _monday.add(Duration(days: day)));
        }
      }

      test('watchRewards is empty before any reward exists', () async {
        await newHero();

        expect(await repo.watchRewards().first, isEmpty);
      });

      test('watchRewards lists available rewards by ascending cost', () async {
        final hero = await newHero();
        await newReward(hero, 'Cinema', RewardTier.large);
        await newReward(hero, 'Pizza', RewardTier.small);
        await newReward(hero, 'Libro', RewardTier.medium);

        final rewards = await repo.watchRewards().first;

        expect(rewards.map((r) => r.name), ['Pizza', 'Libro', 'Cinema']);
      });

      test('watchRewards keeps creation order within the same cost', () async {
        final hero = await newHero();
        await newReward(hero, 'B', RewardTier.small, now: _monday);
        await newReward(
          hero,
          'A',
          RewardTier.small,
          now: _monday.add(const Duration(minutes: 1)),
        );

        final rewards = await repo.watchRewards().first;

        expect(rewards.map((r) => r.name), ['B', 'A']);
      });

      test('watchRewards emits again when a reward is created', () async {
        final hero = await newHero();
        final later = next(repo.watchRewards(), (r) => r.length == 1);

        await newReward(hero, 'Pizza', RewardTier.small);

        expect((await later).single.name, 'Pizza');
      });

      test('a redeemed reward leaves watchRewards', () async {
        final hero = await newHero();
        await earn(hero, 5);
        final pizza = await newReward(hero, 'Pizza', RewardTier.small);
        await newReward(hero, 'Cinema', RewardTier.large);

        await repo.redeemReward(pizza.id, _monday.add(const Duration(days: 6)));

        final rewards = await repo.watchRewards().first;
        expect(rewards.map((r) => r.name), ['Cinema']);
      });

      test('an unaffordable redeem leaves the reward available', () async {
        final hero = await newHero();
        final pizza = await newReward(hero, 'Pizza', RewardTier.small);

        await repo.redeemReward(pizza.id, _monday);

        expect((await repo.watchRewards().first).single.name, 'Pizza');
        expect(await repo.watchRedemptions().first, isEmpty);
      });

      test('watchRedemptions lists receipts, newest first', () async {
        final hero = await newHero();
        await earn(hero, 10);
        final pizza = await newReward(hero, 'Pizza', RewardTier.small);
        final gelato = await newReward(hero, 'Gelato', RewardTier.small);
        final first = _monday.add(const Duration(days: 11));
        final second = _monday.add(const Duration(days: 12));
        await repo.redeemReward(pizza.id, first);
        await repo.redeemReward(gelato.id, second);

        final redemptions = await repo.watchRedemptions().first;

        expect(redemptions.map((r) => r.rewardName), ['Gelato', 'Pizza']);
        expect(redemptions.first.at, second.toUtc());
        expect(redemptions.first.cost, RewardTier.small.cost);
      });

      test('watchRedemptions emits again after a redeem', () async {
        final hero = await newHero();
        await earn(hero, 5);
        final pizza = await newReward(hero, 'Pizza', RewardTier.small);
        final later = next(repo.watchRedemptions(), (r) => r.length == 1);

        await repo.redeemReward(pizza.id, _monday.add(const Duration(days: 6)));

        expect((await later).single.rewardName, 'Pizza');
      });
    });
  });
}

/// Whether the machine zone changes its clock in spring 2026 (run with
/// `TZ=Europe/Rome`). The DST test is skipped otherwise, visibly.
final _hasDst =
    DateTime(2026, 3, 30).difference(DateTime(2026, 3, 29)).inHours == 23;
const _needsDst = 'needs a zone with daylight saving: run TZ=Europe/Rome';

/// A Monday at 10:00, local time.
final _monday = DateTime(2026, 3, 2, 10);

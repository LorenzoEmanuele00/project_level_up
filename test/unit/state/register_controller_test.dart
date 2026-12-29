import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/starter_habits.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/onboarding_controller.dart';
import 'package:levelup/state/register_controller.dart';
import 'package:levelup/state/theme_settings.dart';

final _now = DateTime(2026, 12, 17, 9);

/// Fails the next [failures] registrations.
class _FlakyRepository extends InMemoryGameRepository {
  int failures = 0;

  /// Makes those failures throw an `Error` instead of an `Exception`.
  bool failWithError = false;

  /// How many times a registration reached the repository.
  int calls = 0;

  @override
  Future<GameHero> createHeroWithHabits({
    required AvatarMode avatarMode,
    required AccentKey accent,
    required ThemeKey theme,
    required DateTime now,
    required List<NewHabit> habits,
    String? name,
    String? avatarIcon,
    HeroClass? heroClass,
  }) {
    calls++;
    if (failures > 0) {
      failures--;
      // Like a database error, whose text carries the bound values.
      final text = 'disk full, parameters: $name';
      return Future.error(failWithError ? StateError(text) : Exception(text));
    }
    return super.createHeroWithHabits(
      avatarMode: avatarMode,
      accent: accent,
      theme: theme,
      now: now,
      habits: habits,
      name: name,
      avatarIcon: avatarIcon,
      heroClass: heroClass,
    );
  }
}

void main() {
  late _FlakyRepository repo;
  late ProviderContainer container;
  late ProviderSubscription<RegisterState> screen;

  setUp(() {
    repo = _FlakyRepository();
    container = ProviderContainer(
      overrides: [
        gameRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => _now),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(repo.dispose);
    // The draft is dropped when nobody listens, as when the screen leaves.
    screen = container.listen(registerControllerProvider, (_, _) {});
  });

  RegisterState state() => container.read(registerControllerProvider);
  RegisterController controller() =>
      container.read(registerControllerProvider.notifier);

  Future<void> register() =>
      controller().register(habitName: (habit) => 'habit ${habit.name}');

  test('starts at step 1 with an empty draft', () {
    expect((state().step, state().name), (1, ''));
    expect((state().saving, state().failed), (false, false));
  });

  test('next and back stay between the first and the last step', () {
    controller().back();
    expect(state().step, 1);

    for (var i = 0; i < 9; i++) {
      controller().next();
    }
    expect(state().step, RegisterState.stepCount);

    controller().back();
    expect(state().step, 4);
  });

  test('keeps the draft across steps', () {
    controller()
      ..setName('Ada')
      ..next()
      ..back();

    expect(state().name, 'Ada');
  });

  test('toggleHabit selects and deselects, remembering the hand', () {
    expect(state().habits, isEmpty);
    expect(state().habitsChosenByHand, isFalse);

    controller().toggleHabit(StarterHabit.run);
    expect(state().habits, {StarterHabit.run});
    expect(state().habitsChosenByHand, isTrue);

    controller().toggleHabit(StarterHabit.run);
    expect(state().habits, isEmpty);
    expect(state().habitsChosenByHand, isTrue);
  });

  test('the selection cannot be changed from outside', () {
    controller().toggleHabit(StarterHabit.run);

    expect(
      () => state().habits.add(StarterHabit.water),
      throwsUnsupportedError,
    );
  });

  group('look', () {
    test('starts with the initial and the target icon', () {
      expect(
        (state().avatarMode, state().avatarIcon),
        (AvatarMode.initial, 'target'),
      );
      expect(state().accentChosenByHand, isFalse);
    });

    test('an accent chosen by hand shows at once and is saved', () async {
      controller().chooseAccent(AccentKey.slate);

      expect(container.read(themeSettingsProvider).accent, AccentKey.slate);
      expect(state().accentChosenByHand, isTrue);

      await register();

      expect((await repo.watchHero().first)!.accent, AccentKey.slate);
    });

    test('saves the icon in icon mode', () async {
      controller()
        ..setAvatarMode(AvatarMode.icon)
        ..setAvatarIcon('rocket');

      await register();

      final hero = (await repo.watchHero().first)!;
      expect((hero.avatarMode, hero.avatarIcon), (AvatarMode.icon, 'rocket'));
    });

    test('saves no icon in initial mode', () async {
      controller()
        ..setAvatarIcon('rocket')
        ..setAvatarMode(AvatarMode.initial);

      await register();

      expect((await repo.watchHero().first)!.avatarIcon, isNull);
    });
  });

  group('class', () {
    AccentKey accent() => container.read(themeSettingsProvider).accent;

    test('choosing one preselects its habits and accent', () async {
      controller().chooseClass(HeroClass.scholar);

      expect(state().heroClass, HeroClass.scholar);
      expect(state().habits, {StarterHabit.reading, StarterHabit.study});
      expect(accent(), AccentKey.slate);
      expect(state().accentChosenByHand, isFalse);
      expect(state().habitsChosenByHand, isFalse);

      await register();

      final hero = (await repo.watchHero().first)!;
      expect(
        (hero.heroClass, hero.accent),
        (HeroClass.scholar, AccentKey.slate),
      );
      expect((await repo.watchHabits().first).map((h) => h.name), [
        'habit reading',
        'habit study',
      ]);
    });

    test('changing it replaces both', () {
      controller()
        ..chooseClass(HeroClass.scholar)
        ..chooseClass(HeroClass.monk);

      expect(state().habits, {StarterHabit.meditation, StarterHabit.sleep});
      expect(accent(), AccentKey.sage);
    });

    test('choosing it again deselects and restores the defaults', () {
      controller()
        ..chooseClass(HeroClass.monk)
        ..chooseClass(HeroClass.monk);

      expect(state().heroClass, isNull);
      expect(state().habits, isEmpty);
      expect(accent(), AccentKey.terracotta);
    });

    test('keeps an accent chosen by hand', () {
      controller()
        ..chooseAccent(AccentKey.rose)
        ..chooseClass(HeroClass.monk);

      expect(accent(), AccentKey.rose);
      expect(state().habits, {StarterHabit.meditation, StarterHabit.sleep});

      controller().chooseClass(HeroClass.monk);
      expect(accent(), AccentKey.rose);
    });

    test('keeps the habits chosen by hand', () {
      controller()
        ..toggleHabit(StarterHabit.water)
        ..chooseClass(HeroClass.monk);

      expect(state().habits, {StarterHabit.water});
      expect(accent(), AccentKey.sage);

      controller().chooseClass(HeroClass.monk);
      expect(state().habits, {StarterHabit.water});
    });
  });

  group('register', () {
    test('creates a level 1 hero with the cleaned name', () async {
      controller().setName('  Ada  ');

      await register();

      final hero = (await repo.watchHero().first)!;
      expect(hero.name, 'Ada');
      expect((hero.level, hero.exp, hero.rewardPoints), (1, 0, 0));
      expect(hero.userId, isNull);
      expect(hero.avatarMode, AvatarMode.initial);
      expect(hero.avatarIcon, isNull);
      expect(hero.heroClass, isNull);
      expect((hero.accent, hero.theme), (AccentKey.terracotta, ThemeKey.light));
      expect(state().failed, isFalse);
    });

    test('creates the first three habits when none is chosen', () async {
      await register();

      final habits = await repo.watchHabits().first;
      expect(habits.map((h) => h.name), [
        'habit workout',
        'habit reading',
        'habit meditation',
      ]);
      expect(
        (habits.first.icon, habits.first.difficulty, habits.first.frequency),
        ('gym', Difficulty.hard, Frequency.x3),
      );
      expect(habits.first.hue, HabitHue.red);
    });

    test('creates the chosen habits in catalogue order', () async {
      controller()
        ..toggleHabit(StarterHabit.sleep)
        ..toggleHabit(StarterHabit.water);

      await register();

      expect((await repo.watchHabits().first).map((h) => h.name), [
        'habit water',
        'habit sleep',
      ]);
    });

    test('stores no name for a blank one', () async {
      controller().setName('   ');

      await register();

      expect((await repo.watchHero().first)!.name, isNull);
    });

    test('ignores a second call while saving, and after success', () async {
      final first = register();
      expect(state().saving, isTrue);
      await register();
      await first;
      await register();

      expect(repo.calls, 1);

      expect(state().failed, isFalse);
      expect(await repo.watchHero().first, isNotNull);
    });

    test('a failure is reported and keeps the draft, then retries', () async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      repo.failures = 1;
      controller()
        ..setName('Ada')
        ..next();

      await register();

      expect((state().saving, state().failed), (false, true));
      expect((state().name, state().step), ('Ada', 2));
      expect(reported, hasLength(1));
      expect(reported.single.toString(), isNot(contains('Ada')));
      expect('${reported.single.exception}', isNot(contains('Ada')));
      expect(await repo.watchHero().first, isNull);

      await register();

      expect(state().failed, isFalse);
      expect((await repo.watchHero().first)!.name, 'Ada');
    });

    test('an Error is reported without the data it quotes', () async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      repo
        ..failures = 1
        ..failWithError = true;
      controller().setName('Ada');

      await register();

      expect((state().saving, state().failed), (false, true));
      expect('${reported.single.exception}', isNot(contains('Ada')));
    });

    test('an already existing hero is not shown as a failure', () async {
      await repo.createHero(
        avatarMode: AvatarMode.initial,
        accent: AccentKey.sage,
        theme: ThemeKey.light,
        now: _now,
      );

      await register();

      expect(state().failed, isFalse);
    });

    test('the draft is fresh once saved and the screen has left', () async {
      controller().setName('Ada');
      await register();

      screen.close();
      await container.pump();

      expect((state().step, state().name, state().saving), (1, '', false));
    });

    test('the onboarding starts even if the screen left first', () async {
      final onboarding = container.listen(
        onboardingControllerProvider,
        (_, _) {},
      );
      addTearDown(onboarding.close);
      final saving = register();

      screen.close();
      await container.pump();
      await saving;

      expect(container.read(onboardingControllerProvider), 0);
    });

    test('ignores edits while saving', () async {
      controller().setName('Ada');
      final saving = register();

      controller()
        ..setName('Bob')
        ..next();
      await saving;

      expect((state().name, state().step), ('Ada', 1));
    });
  });
}

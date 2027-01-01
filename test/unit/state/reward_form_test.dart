import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/reward_text.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/reward_form.dart';
import 'package:levelup/state/reward_providers.dart';

final _now = DateTime(2026, 12, 19, 9);
const _fallback = 'New reward';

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

  Future<Reward> addReward({String name = 'Cinema', String? note = 'Fri'}) =>
      repo.createReward(
        heroId: hero.id,
        name: name,
        note: note,
        tier: RewardTier.large,
        now: _now,
      );

  /// Lets the stream providers emit, so the form can read the reward.
  Future<void> settle() async {
    container.listen(availableRewardsProvider, (_, _) {});
    container.listen(heroProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  RewardFormController form([String? rewardId]) {
    final provider = rewardFormControllerProvider(rewardId);
    container.listen(provider, (_, _) {});
    return container.read(provider.notifier);
  }

  RewardFormState stateOf([String? rewardId]) =>
      container.read(rewardFormControllerProvider(rewardId));

  Future<List<Reward>> saved() => repo.watchRewards().first;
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
  group('a new reward', () {
    test('starts with a medium reward and no changes', () async {
      final h = _Harness();
      await h.seedHero();
      h.form();

      final state = h.stateOf();

      expect(state.isEditing, isFalse);
      expect(state.draft.name, '');
      expect(state.draft.note, '');
      expect(state.draft.tier, RewardTier.medium);
      expect(state.hasChanges, isFalse);
      expect(state.saving, isFalse);
    });

    test('each setter changes only its field', () async {
      final h = _Harness();
      await h.seedHero();
      final form = h.form();

      form.setName('Pizza');
      form.setNote('Friday');
      form.setTier(RewardTier.small);

      final draft = h.stateOf().draft;
      expect(
        (draft.name, draft.note, draft.tier),
        ('Pizza', 'Friday', RewardTier.small),
      );
      expect(h.stateOf().hasChanges, isTrue);
    });

    test('has no changes again once a value goes back to the start', () async {
      final h = _Harness();
      await h.seedHero();
      final form = h.form();

      form.setTier(RewardTier.large);
      form.setTier(RewardTier.medium);

      expect(h.stateOf().hasChanges, isFalse);
    });

    test('levelsNeeded follows the tier and rpPerLevel', () async {
      final h = _Harness();
      await h.seedHero();
      final form = h.form();

      expect(h.stateOf().levelsNeeded, 5);
      form.setTier(RewardTier.small);
      expect(h.stateOf().levelsNeeded, 2);
      form.setTier(RewardTier.large);
      expect(h.stateOf().levelsNeeded, 12);
    });

    test('save creates the reward for the hero and returns true', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();
      form.setName('Pizza');
      form.setNote('Friday');
      form.setTier(RewardTier.small);

      final done = await form.save(fallbackName: _fallback);

      expect(done, isTrue);
      final reward = (await h.saved()).single;
      expect(
        (reward.name, reward.note, reward.tier),
        ('Pizza', 'Friday', RewardTier.small),
      );
      expect(h.stateOf().saving, isFalse);
    });

    test('save uses the fallback name when the name is blank', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();
      form.setName('   ');

      await form.save(fallbackName: _fallback);

      expect((await h.saved()).single.name, _fallback);
    });

    test('save trims and cuts the name and drops a blank note', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();
      form.setName('  ${'a' * (maxRewardNameLength + 5)}  ');
      form.setNote('   ');

      await form.save(fallbackName: _fallback);

      final reward = (await h.saved()).single;
      expect(reward.name, 'a' * maxRewardNameLength);
      expect(reward.note, isNull);
    });

    test('changes made while a save is running are ignored', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();
      final form = h.form();
      form.setName('Pizza');

      final saving = form.save(fallbackName: _fallback);
      form.setName('Other');
      form.setNote('x');
      form.setTier(RewardTier.large);

      final draft = h.stateOf().draft;
      expect(
        (draft.name, draft.note, draft.tier),
        ('Pizza', '', RewardTier.medium),
      );
      expect(await saving, isTrue);
      expect((await h.saved()).single.name, 'Pizza');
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
      expect(await h.saved(), hasLength(1));
    });

    test('save without a hero reports the error and returns false', () async {
      final h = _Harness();
      await h.settle();
      final form = h.form();
      var done = true;

      final reported = await _reported(() async {
        done = await form.save(fallbackName: _fallback);
      });

      expect(done, isFalse);
      expect(reported, hasLength(1));
      expect(h.stateOf().saving, isFalse);
      expect(await h.saved(), isEmpty);
    });

    test('delete does nothing on a new reward', () async {
      final h = _Harness();
      await h.seedHero();
      final form = h.form();

      expect(await form.delete(), isFalse);
    });
  });

  group('an existing reward', () {
    test('starts from the saved values, with no changes', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward();
      await h.settle();
      h.form(reward.id);

      final state = h.stateOf(reward.id);

      expect(state.isEditing, isTrue);
      expect(
        (state.draft.name, state.draft.note, state.draft.tier),
        ('Cinema', 'Fri', RewardTier.large),
      );
      expect(state.hasChanges, isFalse);
    });

    test('a reward with no note starts with an empty note', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward(note: null);
      await h.settle();
      h.form(reward.id);

      expect(h.stateOf(reward.id).draft.note, '');
    });

    test('save updates the same reward and clears an emptied note', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward();
      await h.settle();
      final form = h.form(reward.id);
      form.setName('Teatro');
      form.setNote('');
      form.setTier(RewardTier.small);

      final done = await form.save(fallbackName: _fallback);

      expect(done, isTrue);
      final updated = (await h.saved()).single;
      expect(updated.id, reward.id);
      expect(
        (updated.name, updated.note, updated.tier),
        ('Teatro', null, RewardTier.small),
      );
    });

    test('delete removes the reward and returns true', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward();
      await h.settle();
      final form = h.form(reward.id);

      final done = await form.delete();

      expect(done, isTrue);
      expect(await h.saved(), isEmpty);
      expect(h.stateOf(reward.id).saving, isFalse);
    });

    test('delete failing reports the error and returns false', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward();
      await h.settle();
      final form = h.form(reward.id);
      await h.repo.deleteReward(reward.id, DateTime(2026, 3, 2));
      var done = true;

      final reported = await _reported(() async {
        done = await form.delete();
      });

      expect(done, isFalse);
      expect(reported, hasLength(1));
      expect(h.stateOf(reward.id).saving, isFalse);
    });

    test(
      'save on a reward deleted meanwhile reports and returns false',
      () async {
        final h = _Harness();
        await h.seedHero();
        final reward = await h.addReward();
        await h.settle();
        final form = h.form(reward.id);
        await h.repo.deleteReward(reward.id, DateTime(2026, 3, 2));
        form.setName('x');
        var done = true;

        final reported = await _reported(() async {
          done = await form.save(fallbackName: _fallback);
        });

        expect(done, isFalse);
        expect(reported, hasLength(1));
      },
    );
  });

  group('a failure', () {
    test(
      'a save that fails is reported as "other" and cleared by an edit',
      () async {
        final h = _Harness();
        await h.settle();
        final form = h.form();
        await _reported(() async {
          await form.save(fallbackName: _fallback);
        });

        expect(h.stateOf().failure, RewardFormFailure.other);

        form.setName('x');
        expect(h.stateOf().failure, isNull);
      },
    );

    test('saving a reward that is gone is reported as "gone"', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward();
      await h.settle();
      final form = h.form(reward.id);
      await h.repo.deleteReward(reward.id, DateTime(2026, 3, 2));
      form.setName('x');

      await _reported(() async {
        await form.save(fallbackName: _fallback);
      });

      expect(h.stateOf(reward.id).failure, RewardFormFailure.gone);
    });

    test('deleting a reward that is gone is reported as "gone"', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward();
      await h.settle();
      final form = h.form(reward.id);
      await h.repo.deleteReward(reward.id, DateTime(2026, 3, 2));

      await _reported(() async {
        await form.delete();
      });

      expect(h.stateOf(reward.id).failure, RewardFormFailure.gone);
    });

    test('a new attempt clears the previous failure', () async {
      final h = _Harness();
      await h.settle();
      final form = h.form();
      await _reported(() async {
        await form.save(fallbackName: _fallback);
      });
      await h.seedHero();
      await h.settle();

      final done = await form.save(fallbackName: _fallback);

      expect(done, isTrue);
      expect(h.stateOf().failure, isNull);
    });
  });

  group('hasChanges', () {
    test('ignores spaces that saving would drop anyway', () async {
      final h = _Harness();
      await h.seedHero();
      final form = h.form();

      form.setName('   ');
      form.setNote(' \n ');

      expect(h.stateOf().hasChanges, isFalse);
    });

    test('sees a real change in the name or the note', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward(note: null);
      await h.settle();
      final form = h.form(reward.id);

      form.setNote(' x ');

      expect(h.stateOf(reward.id).hasChanges, isTrue);
    });
  });

  group('rewardProvider', () {
    test('finds an available reward by id', () async {
      final h = _Harness();
      await h.seedHero();
      final reward = await h.addReward();
      await h.settle();

      expect(h.container.read(rewardProvider(reward.id)).value, reward);
    });

    test('is null for an unknown id', () async {
      final h = _Harness();
      await h.seedHero();
      await h.settle();

      final found = h.container.read(rewardProvider('nope'));

      expect(found.hasValue, isTrue);
      expect(found.value, isNull);
    });
  });
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/reward_providers.dart';

final _now = DateTime(2026, 12, 19, 9);

/// An in-memory repository whose `redeemReward` can be held back or made to
/// fail, to exercise the controller's guards.
class _ControlledRepository extends InMemoryGameRepository {
  Object? redeemError;
  Completer<void>? gate;
  int redeemCalls = 0;

  @override
  Future<RedeemResult> redeemReward(String rewardId, DateTime now) async {
    redeemCalls++;
    final error = redeemError;
    if (error != null) throw error;
    await gate?.future;
    return super.redeemReward(rewardId, now);
  }
}

void main() {
  late _ControlledRepository repo;
  late ProviderContainer container;
  late GameHero hero;

  RewardRedeemController controller() =>
      container.read(rewardRedeemControllerProvider.notifier);

  Future<Reward> newReward(String name, RewardTier tier) =>
      repo.createReward(heroId: hero.id, name: name, tier: tier, now: _now);

  /// Gives the hero 10 reward points by completing a hard habit five days.
  Future<void> earnTenPoints() async {
    final habit = await repo.createHabit(
      heroId: hero.id,
      name: 'Read',
      icon: 'book',
      difficulty: Difficulty.hard,
      frequency: Frequency.daily,
      hue: HabitHue.teal,
      now: _now,
    );
    for (var day = 0; day < 5; day++) {
      await repo.completeHabit(habit.id, _now.add(Duration(days: day)));
    }
  }

  setUp(() async {
    repo = _ControlledRepository();
    hero = await repo.createHero(
      avatarMode: AvatarMode.initial,
      accent: AccentKey.terracotta,
      theme: ThemeKey.light,
      now: _now,
    );
    container = ProviderContainer(
      overrides: [
        gameRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(
          () => _now.add(const Duration(days: 6)),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  group('reward providers', () {
    test('availableRewardsProvider follows the available rewards', () async {
      await newReward('Cinema', RewardTier.large);
      await newReward('Pizza', RewardTier.small);

      // A listener keeps the stream provider active (Riverpod 3 pauses
      // providers nobody listens to).
      final sub = container.listen(availableRewardsProvider, (_, _) {});
      addTearDown(sub.close);

      final rewards = await container.read(availableRewardsProvider.future);

      expect(rewards.map((r) => r.name), ['Pizza', 'Cinema']);
    });

    test('redemptionsProvider follows the receipts', () async {
      await earnTenPoints();
      final pizza = await newReward('Pizza', RewardTier.small);
      await repo.redeemReward(pizza.id, _now.add(const Duration(days: 6)));

      final sub = container.listen(redemptionsProvider, (_, _) {});
      addTearDown(sub.close);

      final redemptions = await container.read(redemptionsProvider.future);

      expect(redemptions.map((r) => r.rewardName), ['Pizza']);
    });
  });

  group('RewardRedeemController', () {
    test('starts with no celebration', () {
      expect(container.read(rewardRedeemControllerProvider), isNull);
    });

    test(
      'redeeming with enough points returns and shows the receipt',
      () async {
        await earnTenPoints();
        final pizza = await newReward('Pizza', RewardTier.small);

        final result = await controller().redeem(pizza.id);

        expect(result, isA<Redeemed>());
        final shown = container.read(rewardRedeemControllerProvider);
        expect(shown?.redemption.rewardName, 'Pizza');
        expect(shown?.hero.rewardPoints, 0);
      },
    );

    test(
      'without enough points it reports the missing ones, no overlay',
      () async {
        final pizza = await newReward('Pizza', RewardTier.small);

        final result = await controller().redeem(pizza.id);

        expect(result, isA<InsufficientPoints>());
        expect((result as InsufficientPoints).missing, RewardTier.small.cost);
        expect(container.read(rewardRedeemControllerProvider), isNull);
      },
    );

    test('dismiss closes the overlay', () async {
      await earnTenPoints();
      final pizza = await newReward('Pizza', RewardTier.small);
      await controller().redeem(pizza.id);

      controller().dismiss();

      expect(container.read(rewardRedeemControllerProvider), isNull);
    });

    test('a second call while the first is saving is ignored', () async {
      await earnTenPoints();
      final pizza = await newReward('Pizza', RewardTier.small);
      repo.gate = Completer<void>();

      final first = controller().redeem(pizza.id);
      final second = await controller().redeem(pizza.id);
      repo.gate!.complete();
      await first;

      expect(second, isNull);
      expect(repo.redeemCalls, 1);
    });

    test('a call for another reward while one is saving is ignored', () async {
      await earnTenPoints();
      final pizza = await newReward('Pizza', RewardTier.small);
      final gelato = await newReward('Gelato', RewardTier.small);
      repo.gate = Completer<void>();

      final first = controller().redeem(pizza.id);
      final second = await controller().redeem(gelato.id);
      repo.gate!.complete();
      await first;

      expect(second, isNull);
      expect(repo.redeemCalls, 1);
      expect(
        container.read(rewardRedeemControllerProvider)?.redemption.rewardName,
        'Pizza',
      );
    });

    test('an already redeemed reward is ignored without error', () async {
      repo.redeemError = const RewardAlreadyRedeemedException('r1');
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      final result = await controller().redeem('r1');

      expect(result, isNull);
      expect(errors, isEmpty);
      expect(container.read(rewardRedeemControllerProvider), isNull);
    });

    test('another failure is reported and the reward can be retried', () async {
      await earnTenPoints();
      final pizza = await newReward('Pizza', RewardTier.small);
      repo.redeemError = StateError('disk full');
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      final failed = await controller().redeem(pizza.id);
      repo.redeemError = null;
      final retried = await controller().redeem(pizza.id);

      expect(failed, isNull);
      expect(errors, hasLength(1));
      expect(retried, isA<Redeemed>());
    });
  });
}

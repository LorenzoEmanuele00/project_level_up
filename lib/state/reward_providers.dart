import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/state/game_providers.dart';

/// The rewards not redeemed yet, by ascending cost.
final availableRewardsProvider = StreamProvider<List<Reward>>(
  (ref) => ref.watch(gameRepositoryProvider).watchRewards(),
);

/// The available reward with [id]; null when there is none (unknown, deleted
/// or already redeemed). It follows the stored rewards.
final rewardProvider = Provider.family<AsyncValue<Reward?>, String>((ref, id) {
  final rewards = ref.watch(availableRewardsProvider);
  return rewards.whenData(
    (all) => all.where((reward) => reward.id == id).firstOrNull,
  );
});

/// The receipts of redeemed rewards, newest first.
final redemptionsProvider = StreamProvider<List<Redemption>>(
  (ref) => ref.watch(gameRepositoryProvider).watchRedemptions(),
);

/// Redeems rewards and holds the receipt to celebrate.
///
/// The state is the [Redeemed] result on screen (the "reward unlocked"
/// overlay), or null when there is none.
class RewardRedeemController extends Notifier<Redeemed?> {
  bool _saving = false;

  @override
  Redeemed? build() => null;

  /// Redeems [rewardId] now.
  ///
  /// Returns [Redeemed] (and shows the overlay) or [InsufficientPoints] (so
  /// the caller can show the toast). Returns null when nothing was done: any
  /// other call while one is saving (so a celebration is never replaced by
  /// the next before it is seen, and a double tap pays once), a reward
  /// already redeemed (the streams are about to drop it) or a failure, which
  /// is reported to [FlutterError] and leaves the reward available.
  Future<RedeemResult?> redeem(String rewardId) async {
    if (_saving) return null;
    _saving = true;
    try {
      final result = await ref
          .read(gameRepositoryProvider)
          .redeemReward(rewardId, ref.read(clockProvider)());
      if (result is Redeemed) state = result;
      return result;
    } on RewardAlreadyRedeemedException {
      return null;
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: sanitizedError(error),
          stack: stackTrace,
          library: 'levelup',
          context: ErrorDescription('while redeeming a reward'),
        ),
      );
      ref.read(errorNoticeProvider.notifier).show(ErrorNotice.redeem);
      return null;
    } finally {
      _saving = false;
    }
  }

  /// Closes the overlay.
  void dismiss() => state = null;
}

final rewardRedeemControllerProvider =
    NotifierProvider<RewardRedeemController, Redeemed?>(
      RewardRedeemController.new,
    );
